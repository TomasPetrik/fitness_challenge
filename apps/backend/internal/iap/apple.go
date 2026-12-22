package iap

import (
	"context"
	"errors"
	"strings"
	"sync"
	"time"

	"fitness_challenge/backend/internal/entitlement"
)

var (
	errProductNotFound      = errors.New("product not found")
	errAccountEmailNotFound = errors.New("account email not found")
	errAppleNotConfigured   = errors.New("apple verify not configured")
	errAppleBundleMismatch  = errors.New("apple bundle id mismatch")
	errAppleEnvMismatch     = errors.New("apple environment mismatch")
	errAppleProductMismatch = errors.New("apple product id mismatch")
	errAppleTxInvalid       = errors.New("apple transaction invalid")
)

// AppleRuntime holds verification, App Store Server API access, and ledger storage.
type AppleRuntime struct {
	BundleID      string
	Environment   string
	AcceptSandbox bool
	Verifier      *AppleJWSVerifier
	API           AppleAPI
	Ledger        AppleLedger
	Entitlements  EntitlementWriter
	Now           func() time.Time
	originalLocks sync.Map
}

func (a *AppleRuntime) now() time.Time {
	if a != nil && a.Now != nil {
		return a.Now().UTC()
	}
	return time.Now().UTC()
}

func (a *AppleRuntime) ready() error {
	if a == nil || a.Verifier == nil || a.API == nil || a.Ledger == nil || a.Entitlements == nil {
		return errAppleNotConfigured
	}
	if strings.TrimSpace(a.BundleID) == "" {
		return errAppleNotConfigured
	}
	return nil
}

func (s *Service) ConfirmApple(
	ctx context.Context,
	userID, catalogProductID, signedTransaction, clientIP string,
) (entitlement.Summary, error) {
	if err := s.appleReady(); err != nil {
		return entitlement.Summary{}, err
	}
	return s.Apple.confirm(ctx, userID, catalogProductID, signedTransaction, clientIP)
}

func (s *Service) SyncApple(
	ctx context.Context,
	userID string,
	signedTransactions []string,
	clientIP string,
) (entitlement.Summary, error) {
	if err := s.appleReady(); err != nil {
		return entitlement.Summary{}, err
	}
	return s.Apple.sync(ctx, userID, signedTransactions, clientIP)
}

func (s *Service) HandleAppleNotification(ctx context.Context, signedPayload string) error {
	if err := s.appleReady(); err != nil {
		return err
	}
	return s.Apple.handleNotification(ctx, signedPayload)
}

func (s *Service) appleReady() error {
	if s == nil || s.Apple == nil {
		return errAppleNotConfigured
	}
	return s.Apple.ready()
}

func (a *AppleRuntime) confirm(
	ctx context.Context,
	userID, catalogProductID, signedTransaction, clientIP string,
) (entitlement.Summary, error) {
	tx, err := a.verifyClientTransaction(ctx, signedTransaction)
	if err != nil {
		return entitlement.Summary{}, err
	}
	product, err := a.resolveProduct(ctx, catalogProductID, tx.ProductID)
	if err != nil {
		return entitlement.Summary{}, err
	}
	if err := a.applyVerified(ctx, userID, product, tx, clientIP, true); err != nil {
		return entitlement.Summary{}, err
	}
	return a.Entitlements.ForUser(ctx, userID)
}

func (a *AppleRuntime) sync(
	ctx context.Context,
	userID string,
	signedTransactions []string,
	clientIP string,
) (entitlement.Summary, error) {
	for _, signed := range signedTransactions {
		signed = strings.TrimSpace(signed)
		if signed == "" {
			continue
		}
		tx, err := a.verifyClientTransaction(ctx, signed)
		if err != nil {
			return entitlement.Summary{}, err
		}
		product, err := a.Ledger.ProductByAppleID(ctx, tx.ProductID)
		if err != nil {
			return entitlement.Summary{}, err
		}
		if err := a.applyVerified(ctx, userID, product, tx, clientIP, true); err != nil {
			return entitlement.Summary{}, err
		}
	}
	return a.Entitlements.ForUser(ctx, userID)
}

func (a *AppleRuntime) handleNotification(ctx context.Context, signedPayload string) error {
	var note AppleNotification
	if err := a.Verifier.VerifyAndDecode(signedPayload, &note); err != nil {
		return err
	}
	if strings.TrimSpace(note.NotificationUUID) == "" {
		return errors.New("apple notification uuid missing")
	}
	if note.NotificationType == "TEST" {
		already, err := a.Ledger.BeginNotification(ctx, note.NotificationUUID, note.NotificationType, note.Subtype, "", note.Data.Environment, millisTime(note.SignedDate))
		if err != nil {
			return err
		}
		if already {
			return nil
		}
		return a.Ledger.FinishNotification(ctx, note.NotificationUUID, "processed")
	}
	if note.Data.BundleID != "" && note.Data.BundleID != a.BundleID {
		return errAppleBundleMismatch
	}
	if err := a.checkEnvironment(note.Data.Environment); err != nil {
		return err
	}
	var tx AppleTransaction
	if note.Data.SignedTransactionInfo != "" {
		if err := a.Verifier.VerifyAndDecode(note.Data.SignedTransactionInfo, &tx); err != nil {
			return err
		}
	}
	already, err := a.Ledger.BeginNotification(
		ctx, note.NotificationUUID, note.NotificationType, note.Subtype,
		tx.OriginalTransactionID, firstNonEmpty(note.Data.Environment, tx.Environment), millisTime(note.SignedDate),
	)
	if err != nil {
		return err
	}
	if already {
		return nil
	}
	if tx.TransactionID == "" {
		_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "ignored")
		return nil
	}
	verified, err := a.refreshFromAPI(ctx, tx)
	if err != nil {
		_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "failed")
		return err
	}
	product, err := a.Ledger.ProductByAppleID(ctx, verified.ProductID)
	if err != nil {
		_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "failed")
		return err
	}
	userID, err := a.resolveNotificationUser(ctx, verified)
	if err != nil {
		_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "failed")
		return err
	}
	if userID == "" {
		// Purchase is authentic but not yet bound to an account. Persist and wait for client sync.
		if err := a.recordTransaction(ctx, "", product, verified, "active"); err != nil {
			_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "failed")
			return err
		}
		return a.Ledger.FinishNotification(ctx, note.NotificationUUID, "processed")
	}
	if err := a.applyNotification(ctx, userID, product, verified, note); err != nil {
		_ = a.Ledger.FinishNotification(ctx, note.NotificationUUID, "failed")
		return err
	}
	return a.Ledger.FinishNotification(ctx, note.NotificationUUID, "processed")
}

func (a *AppleRuntime) verifyClientTransaction(ctx context.Context, signed string) (AppleTransaction, error) {
	var clientTx AppleTransaction
	if err := a.Verifier.VerifyAndDecode(signed, &clientTx); err != nil {
		return AppleTransaction{}, errAppleTxInvalid
	}
	if err := a.validateIdentity(clientTx); err != nil {
		return AppleTransaction{}, err
	}
	return a.refreshFromAPI(ctx, clientTx)
}

func (a *AppleRuntime) refreshFromAPI(ctx context.Context, tx AppleTransaction) (AppleTransaction, error) {
	envs := []string{normalizeAppleEnv(tx.Environment)}
	if a.AcceptSandbox && envs[0] != "Sandbox" {
		envs = append(envs, "Sandbox")
	}
	if envs[0] != "Production" && normalizeAppleEnv(a.Environment) == "Production" {
		envs = append(envs, "Production")
	}
	var lastErr error
	for _, env := range uniqueStrings(envs) {
		signed, err := a.API.GetTransaction(ctx, env, tx.TransactionID)
		if err != nil {
			lastErr = err
			continue
		}
		var latest AppleTransaction
		if err := a.Verifier.VerifyAndDecode(signed, &latest); err != nil {
			return AppleTransaction{}, errAppleTxInvalid
		}
		if latest.TransactionID != tx.TransactionID || latest.OriginalTransactionID != tx.OriginalTransactionID {
			return AppleTransaction{}, errAppleTxInvalid
		}
		if err := a.validateIdentity(latest); err != nil {
			return AppleTransaction{}, err
		}
		return latest, nil
	}
	if lastErr == nil {
		lastErr = errAppleTxInvalid
	}
	return AppleTransaction{}, lastErr
}

func (a *AppleRuntime) validateIdentity(tx AppleTransaction) error {
	if tx.TransactionID == "" || tx.OriginalTransactionID == "" || tx.ProductID == "" {
		return errAppleTxInvalid
	}
	if tx.BundleID != a.BundleID {
		return errAppleBundleMismatch
	}
	return a.checkEnvironment(tx.Environment)
}

func (a *AppleRuntime) checkEnvironment(environment string) error {
	got := normalizeAppleEnv(environment)
	want := normalizeAppleEnv(a.Environment)
	if got == "" {
		return errAppleEnvMismatch
	}
	if got == want {
		return nil
	}
	if a.AcceptSandbox && got == "Sandbox" {
		return nil
	}
	return errAppleEnvMismatch
}

func (a *AppleRuntime) resolveProduct(ctx context.Context, catalogProductID, appleProductID string) (AppleProduct, error) {
	byApple, err := a.Ledger.ProductByAppleID(ctx, appleProductID)
	if err != nil {
		return AppleProduct{}, err
	}
	if catalogProductID != "" && catalogProductID != byApple.CatalogID {
		return AppleProduct{}, errAppleProductMismatch
	}
	return byApple, nil
}

func (a *AppleRuntime) applyVerified(
	ctx context.Context,
	userID string,
	product AppleProduct,
	tx AppleTransaction,
	clientIP string,
	bindUser bool,
) error {
	unlock := a.lockOriginal(tx.OriginalTransactionID)
	defer unlock()
	if owner, err := a.Ledger.OwnerByOriginal(ctx, tx.OriginalTransactionID); err != nil {
		return err
	} else if owner != "" && owner != userID {
		return errPurchaseLinkedElsewhere
	}
	if err := a.ensureAppleRefsFree(ctx, userID, tx, product); err != nil {
		return err
	}
	return a.applyState(ctx, userID, product, tx, clientIP, bindUser, "")
}

func (a *AppleRuntime) applyNotification(
	ctx context.Context,
	userID string,
	product AppleProduct,
	tx AppleTransaction,
	note AppleNotification,
) error {
	unlock := a.lockOriginal(tx.OriginalTransactionID)
	defer unlock()
	if owner, err := a.Ledger.OwnerByOriginal(ctx, tx.OriginalTransactionID); err != nil {
		return err
	} else if owner != "" && owner != userID {
		return errPurchaseLinkedElsewhere
	}
	return a.applyState(ctx, userID, product, tx, "", true, note.NotificationType)
}

func (a *AppleRuntime) applyState(
	ctx context.Context,
	userID string,
	product AppleProduct,
	tx AppleTransaction,
	clientIP string,
	bindUser bool,
	notificationType string,
) error {
	now := a.now()
	signedAt := millisOrNow(tx.SignedDate, now)
	if product.Kind == "subscription" {
		if existing, ok, err := a.Ledger.LoadSubscription(ctx, tx.OriginalTransactionID); err != nil {
			return err
		} else if ok && signedAt.Before(existing.LastSignedAt) && notificationType != "REFUND" && notificationType != "REVOKE" {
			// Older event: keep the newer stored state, but still record the transaction id.
			return a.recordTransaction(ctx, userID, product, tx, existing.Status)
		}
	}
	status, closeStatus := appleAccessDecision(product, tx, notificationType, now)
	if err := a.recordTransaction(ctx, userID, product, tx, status); err != nil {
		return err
	}
	if product.Kind == "subscription" {
		sub := RecordedAppleSub{
			OriginalTransactionID: tx.OriginalTransactionID,
			UserID:                userID,
			CatalogProductID:      product.CatalogID,
			AppleProductID:        product.AppleProductID,
			Environment:           normalizeAppleEnv(tx.Environment),
			Status:                status,
			AutoRenew:             closeStatus == "",
			StartedAt:             millisOrNow(tx.OriginalPurchaseDate, millisOrNow(tx.PurchaseDate, now)),
			ExpiresAt:             millisTime(tx.ExpiresDate),
			LastSignedAt:          signedAt,
			LastTransactionID:     tx.TransactionID,
		}
		if existing, ok, err := a.Ledger.LoadSubscription(ctx, tx.OriginalTransactionID); err != nil {
			return err
		} else if ok && !existing.StartedAt.IsZero() {
			sub.StartedAt = existing.StartedAt
			if userID == "" {
				sub.UserID = existing.UserID
			}
		}
		if err := a.Ledger.SaveSubscription(ctx, sub); err != nil {
			return err
		}
	}
	if userID == "" || !bindUser {
		return nil
	}
	email, err := a.Ledger.EmailByUserID(ctx, userID)
	if err != nil {
		return err
	}
	ref := tx.OriginalTransactionID
	if closeStatus != "" {
		return a.Entitlements.CloseStoreRef(ctx, "apple", ref, closeStatus)
	}
	switch product.Kind {
	case "subscription":
		return a.Entitlements.UpsertStore(ctx, entitlement.Grant{
			Email: email, Type: "subscription", ProductID: product.CatalogID,
			ValidUntil: millisTime(tx.ExpiresDate), Source: "apple", ExternalRef: ref, IP: clientIP,
		})
	case "plan", "upgrade":
		if err := a.Entitlements.UpsertStore(ctx, entitlement.Grant{
			Email: email, Type: "purchased_program", ProductID: product.CatalogID,
			Source: "apple", ExternalRef: ref + ":program", IP: clientIP,
		}); err != nil {
			return err
		}
		if product.IncludesPremium {
			return a.Entitlements.UpsertStore(ctx, entitlement.Grant{
				Email: email, Type: "premium", ProductID: product.CatalogID,
				Source: "apple", ExternalRef: ref + ":premium", IP: clientIP,
			})
		}
		return nil
	default:
		return errors.New("product kind not purchasable in app")
	}
}

func appleAccessDecision(product AppleProduct, tx AppleTransaction, notificationType string, now time.Time) (status, closeStatus string) {
	if tx.RevocationDate > 0 || notificationType == "REFUND" || notificationType == "REVOKE" {
		if notificationType == "REFUND" || tx.RevocationDate > 0 {
			return "refunded", "refunded"
		}
		return "revoked", "revoked"
	}
	if notificationType == "REFUND_REVERSED" {
		return "active", ""
	}
	if product.Kind == "subscription" {
		expires := millisTime(tx.ExpiresDate)
		if notificationType == "EXPIRED" || notificationType == "GRACE_PERIOD_EXPIRED" || (expires != nil && !expires.After(now) && notificationType != "DID_FAIL_TO_RENEW") {
			return "expired", "expired"
		}
		if notificationType == "DID_FAIL_TO_RENEW" && expires != nil && expires.After(now) {
			return "billing_retry", ""
		}
		if expires != nil && !expires.After(now) {
			return "expired", "expired"
		}
		return "active", ""
	}
	return "active", ""
}

func (a *AppleRuntime) recordTransaction(ctx context.Context, userID string, product AppleProduct, tx AppleTransaction, status string) error {
	if status == "billing_retry" || status == "grace_period" {
		status = "active"
	}
	return a.Ledger.SaveTransaction(ctx, RecordedAppleTx{
		UserID:                userID,
		TransactionID:         tx.TransactionID,
		OriginalTransactionID: tx.OriginalTransactionID,
		CatalogProductID:      product.CatalogID,
		AppleProductID:        tx.ProductID,
		ProductType:           tx.Type,
		Environment:           normalizeAppleEnv(tx.Environment),
		BundleID:              tx.BundleID,
		AppAccountToken:       tx.AppAccountToken,
		PurchaseAt:            millisOrNow(tx.PurchaseDate, a.now()),
		ExpiresAt:             millisTime(tx.ExpiresDate),
		RevokedAt:             millisTime(tx.RevocationDate),
		SignedAt:              millisOrNow(tx.SignedDate, a.now()),
		Status:                status,
	})
}

func (a *AppleRuntime) resolveNotificationUser(ctx context.Context, tx AppleTransaction) (string, error) {
	if owner, err := a.Ledger.OwnerByOriginal(ctx, tx.OriginalTransactionID); err != nil {
		return "", err
	} else if owner != "" {
		return owner, nil
	}
	if token := strings.TrimSpace(tx.AppAccountToken); token != "" {
		return a.Ledger.UserIDByAccountToken(ctx, token)
	}
	return "", nil
}

func (a *AppleRuntime) ensureAppleRefsFree(ctx context.Context, userID string, tx AppleTransaction, product AppleProduct) error {
	refs := []string{tx.OriginalTransactionID}
	if product.Kind != "subscription" {
		refs = []string{tx.OriginalTransactionID + ":program"}
		if product.IncludesPremium {
			refs = append(refs, tx.OriginalTransactionID+":premium")
		}
	}
	for _, ref := range refs {
		owner, err := a.Entitlements.ActiveOwnerForRef(ctx, "apple", ref)
		if err != nil {
			return err
		}
		if owner != "" && owner != userID {
			return errPurchaseLinkedElsewhere
		}
	}
	return nil
}

func (a *AppleRuntime) lockOriginal(original string) func() {
	if a.Ledger != nil {
		return a.Ledger.LockOriginal(original)
	}
	value, _ := a.originalLocks.LoadOrStore(original, &sync.Mutex{})
	mu := value.(*sync.Mutex)
	mu.Lock()
	return mu.Unlock
}

func normalizeAppleEnv(environment string) string {
	switch strings.ToLower(strings.TrimSpace(environment)) {
	case "sandbox":
		return "Sandbox"
	case "production", "prod":
		return "Production"
	default:
		return strings.TrimSpace(environment)
	}
}

func firstNonEmpty(values ...string) string {
	for _, value := range values {
		if strings.TrimSpace(value) != "" {
			return value
		}
	}
	return ""
}

func uniqueStrings(values []string) []string {
	seen := map[string]bool{}
	out := make([]string, 0, len(values))
	for _, value := range values {
		if value == "" || seen[value] {
			continue
		}
		seen[value] = true
		out = append(out, value)
	}
	return out
}
