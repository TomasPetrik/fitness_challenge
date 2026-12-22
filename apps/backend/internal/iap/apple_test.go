package iap

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/asn1"
	"encoding/base64"
	"encoding/json"
	"math/big"
	"sync"
	"testing"
	"time"
)

const (
	testBundleID    = "com.petrixon.fch"
	testUserA       = "11111111-1111-7111-8111-111111111111"
	testUserB       = "22222222-2222-7222-8222-222222222222"
	skuMonthly      = "com.petrixon.fch.premium.monthly"
	skuYearly       = "com.petrixon.fch.premium.yearly"
	skuProgram1     = "com.petrixon.fch.program1.lifetime"
	skuProgram2     = "com.petrixon.fch.program2.lifetime"
	skuProgram3     = "com.petrixon.fch.program3.lifetime"
	catalogMonthly  = "catalog-monthly"
	catalogYearly   = "catalog-yearly"
	catalogProgram1 = "catalog-program-1"
	catalogProgram2 = "catalog-program-2"
	catalogProgram3 = "catalog-program-3"
)

type testPKI struct {
	verifier *AppleJWSVerifier
	leafKey  *ecdsa.PrivateKey
	leaf     *x509.Certificate
	inter    *x509.Certificate
	root     *x509.Certificate
}

type fakeAppleAPI struct {
	mu     sync.Mutex
	signed map[string]string
	calls  int
}

func (f *fakeAppleAPI) GetTransaction(_ context.Context, _, transactionID string) (string, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.calls++
	signed, ok := f.signed[transactionID]
	if !ok {
		return "", errAppleTransactionNotFound
	}
	return signed, nil
}

func (f *fakeAppleAPI) put(txID, signed string) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.signed == nil {
		f.signed = map[string]string{}
	}
	f.signed[txID] = signed
}

func newTestPKI(t *testing.T) testPKI {
	t.Helper()
	rootKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	interKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	leafKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	now := time.Now().UTC()
	root := mustCert(t, &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: "Test Apple Root"},
		NotBefore:             now.Add(-time.Hour),
		NotAfter:              now.Add(24 * time.Hour),
		IsCA:                  true,
		BasicConstraintsValid: true,
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageCRLSign,
	}, nil, &rootKey.PublicKey, rootKey)
	inter := mustCert(t, &x509.Certificate{
		SerialNumber:          big.NewInt(2),
		Subject:               pkix.Name{CommonName: "Test WWDR"},
		NotBefore:             now.Add(-time.Hour),
		NotAfter:              now.Add(24 * time.Hour),
		IsCA:                  true,
		BasicConstraintsValid: true,
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageCRLSign,
		ExtraExtensions:       []pkix.Extension{mustOIDExt(t, appleWWDRIntermediateOID)},
	}, root, &interKey.PublicKey, rootKey)
	leaf := mustCert(t, &x509.Certificate{
		SerialNumber:    big.NewInt(3),
		Subject:         pkix.Name{CommonName: "Test Receipt Signer"},
		NotBefore:       now.Add(-time.Hour),
		NotAfter:        now.Add(24 * time.Hour),
		KeyUsage:        x509.KeyUsageDigitalSignature,
		ExtraExtensions: []pkix.Extension{mustOIDExt(t, appleReceiptSigningOID)},
	}, inter, &leafKey.PublicKey, interKey)
	pool := x509.NewCertPool()
	pool.AddCert(root)
	return testPKI{
		verifier: &AppleJWSVerifier{Roots: pool, RequireAppleOID: true},
		leafKey:  leafKey,
		leaf:     leaf,
		inter:    inter,
		root:     root,
	}
}

func mustOIDExt(t *testing.T, oid string) pkix.Extension {
	t.Helper()
	parsed, err := parseOID(oid)
	if err != nil {
		t.Fatal(err)
	}
	return pkix.Extension{Id: parsed, Value: []byte{0x05, 0x00}}
}

func parseOID(oid string) (asn1.ObjectIdentifier, error) {
	var out asn1.ObjectIdentifier
	cur := 0
	for i := 0; i <= len(oid); i++ {
		if i == len(oid) || oid[i] == '.' {
			n := 0
			for _, ch := range oid[cur:i] {
				n = n*10 + int(ch-'0')
			}
			out = append(out, n)
			cur = i + 1
		}
	}
	return out, nil
}

func mustCert(t *testing.T, tmpl, parent *x509.Certificate, pub *ecdsa.PublicKey, signer *ecdsa.PrivateKey) *x509.Certificate {
	t.Helper()
	if parent == nil {
		parent = tmpl
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, parent, pub, signer)
	if err != nil {
		t.Fatal(err)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	return cert
}

func (p testPKI) sign(t *testing.T, payload any) string {
	t.Helper()
	return signJWS(t, p.leafKey, []*x509.Certificate{p.leaf, p.inter, p.root}, payload)
}

func signJWS(t *testing.T, key *ecdsa.PrivateKey, chain []*x509.Certificate, payload any) string {
	t.Helper()
	x5c := make([]string, 0, len(chain))
	for _, cert := range chain {
		x5c = append(x5c, base64.StdEncoding.EncodeToString(cert.Raw))
	}
	header, err := json.Marshal(map[string]any{"alg": "ES256", "x5c": x5c})
	if err != nil {
		t.Fatal(err)
	}
	body, err := json.Marshal(payload)
	if err != nil {
		t.Fatal(err)
	}
	signing := base64.RawURLEncoding.EncodeToString(header) + "." + base64.RawURLEncoding.EncodeToString(body)
	sum := sha256.Sum256([]byte(signing))
	r, s, err := ecdsa.Sign(rand.Reader, key, sum[:])
	if err != nil {
		t.Fatal(err)
	}
	sig := append(pad32(r), pad32(s)...)
	return signing + "." + base64.RawURLEncoding.EncodeToString(sig)
}

func testRuntime(t *testing.T, pki testPKI, api *fakeAppleAPI, ledger *MemoryLedger) *AppleRuntime {
	t.Helper()
	now := time.Date(2026, 12, 22, 10, 0, 0, 0, time.UTC)
	ledger.Products[skuMonthly] = AppleProduct{CatalogID: catalogMonthly, Kind: "subscription", AppleProductID: skuMonthly, IncludesPremium: true}
	ledger.Products[skuYearly] = AppleProduct{CatalogID: catalogYearly, Kind: "subscription", AppleProductID: skuYearly, IncludesPremium: true}
	ledger.Products[skuProgram1] = AppleProduct{CatalogID: catalogProgram1, Kind: "plan", AppleProductID: skuProgram1, IncludesPremium: true}
	ledger.Products[skuProgram2] = AppleProduct{CatalogID: catalogProgram2, Kind: "plan", AppleProductID: skuProgram2, IncludesPremium: true}
	ledger.Products[skuProgram3] = AppleProduct{CatalogID: catalogProgram3, Kind: "plan", AppleProductID: skuProgram3, IncludesPremium: true}
	ledger.Users[testUserA] = "a@example.com"
	ledger.Users[testUserB] = "b@example.com"
	ledger.Tokens[testUserA] = testUserA
	ledger.Tokens[testUserB] = testUserB
	return &AppleRuntime{
		BundleID:      testBundleID,
		Environment:   "Sandbox",
		AcceptSandbox: true,
		Verifier:      pki.verifier,
		API:           api,
		Ledger:        ledger,
		Entitlements:  ledger,
		Now:           func() time.Time { return now },
	}
}

func sampleTx(productID, txID, original, user string, expires time.Time) AppleTransaction {
	purchase := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	tx := AppleTransaction{
		TransactionID:         txID,
		OriginalTransactionID: original,
		BundleID:              testBundleID,
		ProductID:             productID,
		Type:                  "Auto-Renewable Subscription",
		Environment:           "Sandbox",
		AppAccountToken:       user,
		PurchaseDate:          purchase.UnixMilli(),
		OriginalPurchaseDate:  purchase.UnixMilli(),
		SignedDate:            purchase.UnixMilli(),
	}
	if !expires.IsZero() {
		tx.ExpiresDate = expires.UnixMilli()
	} else {
		tx.Type = "Non-Consumable"
	}
	return tx
}

func TestValidSubscriptionPurchase(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	expires := time.Date(2027, 1, 22, 10, 0, 0, 0, time.UTC)
	tx := sampleTx(skuMonthly, "1001", "1000", testUserA, expires)
	signed := pki.sign(t, tx)
	api.put(tx.TransactionID, signed)

	summary, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, signed, "127.0.0.1")
	if err != nil {
		t.Fatal(err)
	}
	if !summary.Premium || summary.PremiumValidUntil == nil {
		t.Fatalf("expected dated premium, got %+v", summary)
	}
	if api.calls == 0 {
		t.Fatal("server must confirm the purchase with App Store Server API")
	}
	sub, ok, err := ledger.LoadSubscription(context.Background(), "1000")
	if err != nil || !ok {
		t.Fatalf("subscription row missing: %v", err)
	}
	if sub.Status != "active" || sub.ExpiresAt == nil {
		t.Fatalf("subscription state = %+v", sub)
	}
}

func TestForgedTransactionIsRejected(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	expires := time.Date(2027, 1, 22, 10, 0, 0, 0, time.UTC)
	tx := sampleTx(skuMonthly, "1001", "1000", testUserA, expires)

	attacker := newTestPKI(t)
	forged := attacker.sign(t, tx)
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, forged, ""); err == nil {
		t.Fatal("forged client jws must be rejected")
	}

	good := pki.sign(t, tx)
	tampered := good[:len(good)-4] + "AAAA"
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, tampered, ""); err == nil {
		t.Fatal("tampered jws must be rejected")
	}

	api.put(tx.TransactionID, attacker.sign(t, tx))
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, good, ""); err == nil {
		t.Fatal("api payload signed by an untrusted key must be rejected")
	}
	summary, _ := ledger.ForUser(context.Background(), testUserA)
	if summary.Premium {
		t.Fatal("forged purchase must not unlock premium")
	}
}

func TestSubscriptionRenewalExtendsAccess(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	firstExpiry := time.Date(2027, 1, 22, 10, 0, 0, 0, time.UTC)
	first := sampleTx(skuYearly, "2001", "2000", testUserA, firstExpiry)
	api.put(first.TransactionID, pki.sign(t, first))
	if _, err := runtime.confirm(context.Background(), testUserA, catalogYearly, pki.sign(t, first), ""); err != nil {
		t.Fatal(err)
	}

	renewedExpiry := time.Date(2028, 1, 22, 10, 0, 0, 0, time.UTC)
	renewed := sampleTx(skuYearly, "2002", "2000", testUserA, renewedExpiry)
	renewed.SignedDate = time.Date(2027, 1, 22, 10, 0, 0, 0, time.UTC).UnixMilli()
	renewedSigned := pki.sign(t, renewed)
	api.put(renewed.TransactionID, renewedSigned)
	note := AppleNotification{
		NotificationType: "DID_RENEW",
		NotificationUUID: "renew-1",
		SignedDate:       renewed.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: renewedSigned,
		},
	}
	if err := runtime.handleNotification(context.Background(), pki.sign(t, note)); err != nil {
		t.Fatal(err)
	}
	summary, err := ledger.ForUser(context.Background(), testUserA)
	if err != nil {
		t.Fatal(err)
	}
	if !summary.Premium || summary.PremiumValidUntil == nil || !summary.PremiumValidUntil.Equal(renewedExpiry) {
		t.Fatalf("renewal must extend premium, got %+v", summary)
	}
}

func TestSubscriptionExpiryRemovesPremium(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	expires := time.Date(2026, 12, 10, 10, 0, 0, 0, time.UTC)
	tx := sampleTx(skuMonthly, "3001", "3000", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	api.put(tx.TransactionID, pki.sign(t, tx))
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, pki.sign(t, tx), ""); err != nil {
		t.Fatal(err)
	}

	expired := tx
	expired.TransactionID = "3002"
	expired.ExpiresDate = expires.UnixMilli()
	expired.SignedDate = time.Date(2026, 12, 22, 9, 0, 0, 0, time.UTC).UnixMilli()
	expiredSigned := pki.sign(t, expired)
	api.put(expired.TransactionID, expiredSigned)
	note := AppleNotification{
		NotificationType: "EXPIRED",
		NotificationUUID: "expire-1",
		SignedDate:       expired.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: expiredSigned,
		},
	}
	if err := runtime.handleNotification(context.Background(), pki.sign(t, note)); err != nil {
		t.Fatal(err)
	}
	summary, err := ledger.ForUser(context.Background(), testUserA)
	if err != nil {
		t.Fatal(err)
	}
	if summary.Premium {
		t.Fatalf("expired subscription must close premium, got %+v", summary)
	}
}

func TestRefundAndRevokeCloseAccess(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	tx := sampleTx(skuProgram1, "4001", "4000", testUserA, time.Time{})
	api.put(tx.TransactionID, pki.sign(t, tx))
	if _, err := runtime.confirm(context.Background(), testUserA, catalogProgram1, pki.sign(t, tx), ""); err != nil {
		t.Fatal(err)
	}

	refunded := tx
	refunded.RevocationDate = time.Date(2026, 12, 21, 0, 0, 0, 0, time.UTC).UnixMilli()
	refunded.SignedDate = refunded.RevocationDate
	refundedSigned := pki.sign(t, refunded)
	api.put(refunded.TransactionID, refundedSigned)
	note := AppleNotification{
		NotificationType: "REFUND",
		NotificationUUID: "refund-1",
		SignedDate:       refunded.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: refundedSigned,
		},
	}
	if err := runtime.handleNotification(context.Background(), pki.sign(t, note)); err != nil {
		t.Fatal(err)
	}
	summary, _ := ledger.ForUser(context.Background(), testUserA)
	if summary.Premium || len(summary.PurchasedPrograms) != 0 {
		t.Fatalf("refund must close program and premium, got %+v", summary)
	}

	revoked := sampleTx(skuMonthly, "4101", "4100", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	api.put(revoked.TransactionID, pki.sign(t, revoked))
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, pki.sign(t, revoked), ""); err != nil {
		t.Fatal(err)
	}
	revokeNoteTx := revoked
	revokeNoteTx.SignedDate = time.Date(2026, 12, 22, 8, 0, 0, 0, time.UTC).UnixMilli()
	revokeSigned := pki.sign(t, revokeNoteTx)
	api.put(revokeNoteTx.TransactionID, revokeSigned)
	revokeNote := AppleNotification{
		NotificationType: "REVOKE",
		NotificationUUID: "revoke-1",
		SignedDate:       revokeNoteTx.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: revokeSigned,
		},
	}
	if err := runtime.handleNotification(context.Background(), pki.sign(t, revokeNote)); err != nil {
		t.Fatal(err)
	}
	summary, _ = ledger.ForUser(context.Background(), testUserA)
	if summary.Premium {
		t.Fatalf("revoke must close subscription premium, got %+v", summary)
	}
}

func TestLifetimePurchaseForEachProgram(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	cases := []struct {
		sku, catalog, tx, original string
	}{
		{skuProgram1, catalogProgram1, "5101", "5100"},
		{skuProgram2, catalogProgram2, "5201", "5200"},
		{skuProgram3, catalogProgram3, "5301", "5300"},
	}
	for _, item := range cases {
		tx := sampleTx(item.sku, item.tx, item.original, testUserA, time.Time{})
		signed := pki.sign(t, tx)
		api.put(tx.TransactionID, signed)
		summary, err := runtime.confirm(context.Background(), testUserA, item.catalog, signed, "")
		if err != nil {
			t.Fatalf("%s: %v", item.sku, err)
		}
		found := false
		for _, program := range summary.PurchasedPrograms {
			if program.ProductID == item.catalog {
				found = true
			}
		}
		if !found || !summary.Premium || summary.PremiumValidUntil != nil {
			t.Fatalf("%s must unlock program and open-ended premium, got %+v", item.sku, summary)
		}
	}
}

func TestDuplicateNotificationIsIdempotent(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	tx := sampleTx(skuMonthly, "6001", "6000", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	signed := pki.sign(t, tx)
	api.put(tx.TransactionID, signed)
	note := AppleNotification{
		NotificationType: "SUBSCRIBED",
		NotificationUUID: "dup-1",
		SignedDate:       tx.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: signed,
		},
	}
	payload := pki.sign(t, note)
	if err := runtime.handleNotification(context.Background(), payload); err != nil {
		t.Fatal(err)
	}
	if err := runtime.handleNotification(context.Background(), payload); err != nil {
		t.Fatal(err)
	}
	if len(ledger.Grants) != 1 {
		t.Fatalf("duplicate notification must keep one entitlement, got %d", len(ledger.Grants))
	}
}

func TestOutOfOrderNotificationDoesNotRewindExpiry(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	laterExpiry := time.Date(2028, 1, 1, 0, 0, 0, 0, time.UTC)
	later := sampleTx(skuMonthly, "7002", "7000", testUserA, laterExpiry)
	later.SignedDate = time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC).UnixMilli()
	laterSigned := pki.sign(t, later)
	api.put(later.TransactionID, laterSigned)
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, laterSigned, ""); err != nil {
		t.Fatal(err)
	}

	older := sampleTx(skuMonthly, "7001", "7000", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	older.SignedDate = time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC).UnixMilli()
	olderSigned := pki.sign(t, older)
	api.put(older.TransactionID, olderSigned)
	note := AppleNotification{
		NotificationType: "DID_RENEW",
		NotificationUUID: "order-old",
		SignedDate:       older.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: olderSigned,
		},
	}
	if err := runtime.handleNotification(context.Background(), pki.sign(t, note)); err != nil {
		t.Fatal(err)
	}
	summary, _ := ledger.ForUser(context.Background(), testUserA)
	if summary.PremiumValidUntil == nil || !summary.PremiumValidUntil.Equal(laterExpiry) {
		t.Fatalf("older notification must not rewind expiry, got %+v", summary)
	}
}

func TestRestoreAfterSignInOnAnotherDevice(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	tx := sampleTx(skuProgram2, "8001", "8000", testUserA, time.Time{})
	signed := pki.sign(t, tx)
	api.put(tx.TransactionID, signed)
	if _, err := runtime.confirm(context.Background(), testUserA, catalogProgram2, signed, ""); err != nil {
		t.Fatal(err)
	}

	// Second device signs into the same account and only reads server entitlements.
	summary, err := ledger.ForUser(context.Background(), testUserA)
	if err != nil {
		t.Fatal(err)
	}
	if !summary.Premium || len(summary.PurchasedPrograms) != 1 || summary.PurchasedPrograms[0].ProductID != catalogProgram2 {
		t.Fatalf("account entitlements must restore on another device, got %+v", summary)
	}

	if _, err := runtime.sync(context.Background(), testUserB, []string{signed}, ""); err != errPurchaseLinkedElsewhere {
		t.Fatalf("another account must not claim the same Apple purchase, got %v", err)
	}
}

func TestNotificationAndSyncConcurrency(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	tx := sampleTx(skuMonthly, "9001", "9000", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	signed := pki.sign(t, tx)
	api.put(tx.TransactionID, signed)
	note := AppleNotification{
		NotificationType: "SUBSCRIBED",
		NotificationUUID: "race-1",
		SignedDate:       tx.SignedDate,
		Data: AppleNotificationData{
			BundleID: testBundleID, Environment: "Sandbox", SignedTransactionInfo: signed,
		},
	}
	payload := pki.sign(t, note)

	var wg sync.WaitGroup
	errCh := make(chan error, 2)
	wg.Add(2)
	go func() {
		defer wg.Done()
		errCh <- runtime.handleNotification(context.Background(), payload)
	}()
	go func() {
		defer wg.Done()
		_, err := runtime.sync(context.Background(), testUserA, []string{signed}, "")
		errCh <- err
	}()
	wg.Wait()
	close(errCh)
	for err := range errCh {
		if err != nil {
			t.Fatal(err)
		}
	}
	if len(ledger.Grants) != 1 {
		t.Fatalf("concurrent notification and sync must keep one entitlement, got %d", len(ledger.Grants))
	}
	summary, _ := ledger.ForUser(context.Background(), testUserA)
	if !summary.Premium {
		t.Fatal("concurrent processing must leave premium active")
	}
}

func TestHTTPSuccessAloneDoesNotGrant(t *testing.T) {
	pki := newTestPKI(t)
	api := &fakeAppleAPI{}
	ledger := NewMemoryLedger()
	runtime := testRuntime(t, pki, api, ledger)
	tx := sampleTx(skuMonthly, "9101", "9100", testUserA, time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC))
	signed := pki.sign(t, tx)
	// Client JWS is valid, but App Store Server API has no matching transaction.
	if _, err := runtime.confirm(context.Background(), testUserA, catalogMonthly, signed, ""); err == nil {
		t.Fatal("missing App Store Server API confirmation must not grant access")
	}
}
