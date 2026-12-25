package payment

import (
	"context"
	"database/sql"
	"errors"
	"net/url"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"fitness_challenge/backend/internal/catalog"
	"fitness_challenge/backend/internal/deliveryproof"
	"fitness_challenge/backend/internal/entitlement"
	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/mail"
	"fitness_challenge/backend/internal/paymentsettings"

	"github.com/google/uuid"
)

type Service struct {
	DB            *sql.DB
	GoPay         *gopay.Registry
	PaySettings   *paymentsettings.Service
	Entitlements  *entitlement.Service
	Proof         *deliveryproof.Service
	Mail          mail.Sender
	ProgramsDir   string
	LinkSecret    []byte
	PublicBaseURL     string
	LegacyReturnHosts []string
	SandboxGrantEntitlements bool
	Now           func() time.Time
}

type CheckoutContext struct {
	IP                      string
	UserAgent               string
	BuyerFirstName          string
	BuyerLastName           string
	TermsAccepted           bool
	TermsVersion            string
	DigitalContentConsentText string
}

type Created struct {
	OrderID     string `json:"order_id"`
	RedirectURL string `json:"redirect_url"`
}

func (s *Service) now() time.Time {
	if s.Now != nil {
		return s.Now().UTC()
	}
	return time.Now().UTC()
}

func (s *Service) Create(ctx context.Context, productID, email, returnURL string, consent bool, checkout CheckoutContext) (Created, error) {
	if !consent {
		return Created{}, errors.New("digital content consent required")
	}
	if !checkout.TermsAccepted {
		return Created{}, errors.New("terms acceptance required")
	}
	view := s.payView()
	env, err := environmentForCreate(view, s.PaySettings)
	if err != nil {
		return Created{}, errors.New("gopay not configured")
	}
	client, err := s.GoPay.Client(env)
	if err != nil {
		return Created{}, errors.New("gopay not configured")
	}
	email = strings.TrimSpace(strings.ToLower(email))
	if !strings.Contains(email, "@") || len(email) > 255 {
		return Created{}, errors.New("invalid email")
	}
	returnURL, err = s.returnURL(returnURL)
	if err != nil {
		return Created{}, err
	}
	var name string
	var amount int
	var currency string
	var active int
	var kind string
	err = s.DB.QueryRowContext(ctx, `
		SELECT name, price_minor, currency, is_active, product_kind FROM products WHERE id = ?`, productID).
		Scan(&name, &amount, &currency, &active, &kind)
	if errors.Is(err, sql.ErrNoRows) || active != 1 || !catalog.WebCheckoutAllowed(kind) {
		return Created{}, errors.New("product unavailable")
	}
	if err != nil {
		return Created{}, err
	}
	customerID, userID, err := s.customer(ctx, email)
	if err != nil {
		return Created{}, err
	}
	orderID := uuid.Must(uuid.NewV7()).String()
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO orders (id, customer_id, product_id, email, amount_minor, currency, payment_provider, gopay_environment, payment_status, digital_content_consent, digital_content_consent_at)
		VALUES (?, ?, ?, ?, ?, ?, 'gopay', ?, 'pending', 1, ?)`,
		orderID, customerID, productID, email, amount, currency, string(env), s.now())
	if err != nil {
		return Created{}, err
	}
	if s.Proof != nil {
		consentText := checkout.DigitalContentConsentText
		if strings.TrimSpace(consentText) == "" {
			consentText = deliveryproof.DefaultDigitalContentConsentText
		}
		termsVersion := checkout.TermsVersion
		if strings.TrimSpace(termsVersion) == "" {
			termsVersion = deliveryproof.DefaultTermsVersion
		}
		_ = s.Proof.RecordOrder(ctx, deliveryproof.OrderSnapshot{
			OrderID: orderID, OrderNumber: orderID, UserID: userID,
			BuyerFirstName: checkout.BuyerFirstName, BuyerLastName: checkout.BuyerLastName,
			BuyerEmail: email, ProductCode: productID, ProductName: name,
			AmountMinor: amount, Currency: currency,
			CheckoutIP: checkout.IP, CheckoutUserAgent: checkout.UserAgent,
			TermsAccepted: checkout.TermsAccepted, TermsVersion: termsVersion,
			DigitalContentConsent: true, DigitalContentConsentText: consentText,
		})
	}
	notify := strings.TrimRight(s.PublicBaseURL, "/") + "/api/v1/payments/gopay/webhook"
	created, err := client.Create(ctx, orderID, email, name, returnURL, notify, amount, currency)
	if err != nil {
		return Created{}, err
	}
	_, err = s.DB.ExecContext(ctx, `
		UPDATE orders SET payment_provider_reference = ? WHERE id = ?`,
		strconv.FormatInt(created.ID, 10), orderID)
	if err != nil {
		return Created{}, err
	}
	return Created{OrderID: orderID, RedirectURL: created.GatewayURL}, nil
}

type ReturnStatus struct {
	State       string `json:"state"`
	OrderStatus string `json:"order_status"`
	TestMode    bool   `json:"test_mode"`
	ProductName string `json:"product_name"`
	Email       string `json:"email"`
	Mismatch    bool   `json:"mismatch"`
}

func (s *Service) HandleNotification(ctx context.Context, gopayID string) error {
	id, err := strconv.ParseInt(gopayID, 10, 64)
	if err != nil || id <= 0 {
		return errors.New("invalid payment")
	}
	orderID, productID, email, currency, status, reference, name, amount, env, err := s.orderByGoPayRef(ctx, strconv.FormatInt(id, 10))
	if errors.Is(err, errUnknownPayment) {
		return nil
	}
	if err != nil {
		return err
	}
	client, err := s.GoPay.Client(env)
	if err != nil {
		return err
	}
	payment, err := client.Payment(ctx, id)
	if err != nil {
		return err
	}
	if payment.OrderNumber != "" && payment.OrderNumber != orderID {
		return s.finish(ctx, payment, orderID, "failed")
	}
	if reference != "" && reference != strconv.FormatInt(payment.ID, 10) {
		return s.finish(ctx, payment, orderID, "failed")
	}
	return s.applyPayment(ctx, payment, orderID, productID, email, name, amount, currency, status, env)
}

func (s *Service) ReturnStatus(ctx context.Context, gopayID string) (ReturnStatus, error) {
	id, err := strconv.ParseInt(gopayID, 10, 64)
	if err != nil || id <= 0 {
		return ReturnStatus{}, errors.New("invalid payment")
	}
	orderID, _, email, currency, orderStatus, _, name, amount, env, err := s.orderByGoPayRef(ctx, strconv.FormatInt(id, 10))
	if err != nil {
		return ReturnStatus{}, err
	}
	client, err := s.GoPay.Client(env)
	if err != nil {
		return ReturnStatus{}, err
	}
	payment, err := client.Payment(ctx, id)
	if err != nil {
		return ReturnStatus{}, err
	}
	if payment.OrderNumber != "" && payment.OrderNumber != orderID {
		return ReturnStatus{}, errors.New("payment mismatch")
	}
	return ReturnStatus{
		State:       payment.State,
		OrderStatus: orderStatus,
		TestMode:    env == gopay.Sandbox,
		ProductName: name,
		Email:       email,
		Mismatch:    Decide(payment.State, payment.Amount, payment.Currency, amount, currency) == OutcomeReject,
	}, nil
}

func (s *Service) applyPayment(ctx context.Context, payment gopay.Payment, orderID, productID, email, name string, amount int, currency, status string, env gopay.Environment) error {
	outcome := Decide(payment.State, payment.Amount, payment.Currency, amount, currency)
	if outcome == OutcomeReject {
		return s.finish(ctx, payment, orderID, "failed")
	}
	next := OrderStatus(outcome, payment.State)
	switch outcome {
	case OutcomeGrant:
		paidAt := s.now()
		if _, err := s.DB.ExecContext(ctx, `
			UPDATE orders SET payment_status = 'paid', paid_at = ? WHERE id = ? AND payment_status = 'pending'`,
			paidAt, orderID); err != nil {
			return err
		}
		ref := strconv.FormatInt(payment.ID, 10)
		if s.Proof != nil {
			_ = s.Proof.RecordPaymentConfirmed(ctx, deliveryproof.PaymentConfirmed{
				OrderID: orderID, GoPayPaymentID: ref, PaidAt: paidAt,
				PaymentMethod: payment.PaymentInstrument, GoPayState: payment.State,
			})
		}
		grantAccess := env != gopay.Sandbox || s.SandboxGrantEntitlements
		if grantAccess {
			if _, err := s.Entitlements.Grant(ctx, entitlement.Grant{
				Email: email, Type: "purchased_program", ProductID: productID,
				Source: "gopay", OrderID: orderID, ExternalRef: ref + ":program",
			}); err != nil {
				return err
			}
			if _, err := s.Entitlements.Grant(ctx, entitlement.Grant{
				Email: email, Type: "premium", ProductID: productID,
				Source: "gopay", OrderID: orderID, ExternalRef: ref + ":premium",
			}); err != nil {
				return err
			}
			if s.Proof != nil {
				ids, plans, _ := deliveryproof.EntitlementIDsForOrder(ctx, s.DB, orderID)
				_ = s.Proof.RecordEntitlementsGranted(ctx, orderID, ids, plans)
			}
			s.sendReady(ctx, email, name, orderID)
		}
		return s.finish(ctx, payment, orderID, "processed")
	case OutcomeCancel:
		if _, err := s.DB.ExecContext(ctx, `UPDATE orders SET payment_status = ? WHERE id = ? AND payment_status = 'pending'`, next, orderID); err != nil {
			return err
		}
		return s.finish(ctx, payment, orderID, "processed")
	case OutcomeRevoke:
		if _, err := s.DB.ExecContext(ctx, `UPDATE orders SET payment_status = ? WHERE id = ?`, next, orderID); err != nil {
			return err
		}
		if _, err := s.DB.ExecContext(ctx, `UPDATE entitlements SET status = 'refunded' WHERE order_id = ? AND status = 'active'`, orderID); err != nil {
			return err
		}
		if s.Proof != nil {
			_ = s.Proof.RecordRefundOrRevocation(ctx, orderID, payment.State, amount, currency)
		}
		return s.finish(ctx, payment, orderID, "processed")
	case OutcomePending:
		return s.finish(ctx, payment, orderID, "processed")
	}
	return nil
}

func (s *Service) finish(ctx context.Context, payment gopay.Payment, orderID, status string) error {
	err := s.record(ctx, payment, orderID, status)
	if errors.Is(err, errDuplicate) {
		return nil
	}
	return err
}

func (s *Service) OpenPDF(ctx context.Context, orderID, exp, sig string) (*os.File, string, error) {
	if !ValidDownload(s.LinkSecret, orderID, exp, sig, s.now()) {
		return nil, "", errors.New("invalid link")
	}
	var pdf string
	err := s.DB.QueryRowContext(ctx, `
		SELECT COALESCE(p.pdf_path, '')
		FROM orders o
		JOIN products p ON p.id = o.product_id
		JOIN entitlements e ON e.order_id = o.id AND e.entitlement_type = 'purchased_program' AND e.status = 'active'
		WHERE o.id = ? AND o.payment_status = 'paid'`, orderID).Scan(&pdf)
	if err != nil {
		return nil, "", errors.New("unavailable")
	}
	name := filepath.Base(pdf)
	if name == "" || name == "." {
		return nil, "", errors.New("unavailable")
	}
	file, err := os.Open(filepath.Join(s.ProgramsDir, name))
	if err != nil {
		return nil, "", err
	}
	return file, name, nil
}

const openForUserSQL = `
		SELECT COALESCE(p.pdf_path, '')
		FROM entitlements e
		JOIN products p ON p.id = e.product_id
		WHERE e.entitlement_type = 'purchased_program'
		  AND e.status = 'active'
		  AND (e.valid_until IS NULL OR e.valid_until > ?)
		  AND e.product_id = ?
		  AND (e.user_id = ? OR e.customer_id IN (SELECT id FROM customers WHERE user_id = ?))`

func (s *Service) OpenForUser(ctx context.Context, userID, productID string) (*os.File, string, error) {
	var pdf string
	err := s.DB.QueryRowContext(ctx, openForUserSQL, s.now(), productID, userID, userID).Scan(&pdf)
	if err != nil {
		return nil, "", errors.New("unavailable")
	}
	name := filepath.Base(pdf)
	if name == "" || name == "." || name == string(filepath.Separator) {
		return nil, "", errors.New("unavailable")
	}
	file, err := os.Open(filepath.Join(s.ProgramsDir, name))
	if err != nil {
		return nil, "", err
	}
	return file, name, nil
}

const planHTMLForUserSQL = `
		SELECT COALESCE(p.plan_html, '')
		FROM entitlements e
		JOIN products p ON p.id = e.product_id
		WHERE e.entitlement_type = 'purchased_program'
		  AND e.status = 'active'
		  AND (e.valid_until IS NULL OR e.valid_until > ?)
		  AND e.product_id = ?
		  AND (e.user_id = ? OR e.customer_id IN (SELECT id FROM customers WHERE user_id = ?))`

func (s *Service) PlanHTMLForUser(ctx context.Context, userID, productID string) (string, error) {
	var html string
	err := s.DB.QueryRowContext(ctx, planHTMLForUserSQL, s.now(), productID, userID, userID).Scan(&html)
	if err != nil {
		return "", errors.New("unavailable")
	}
	if strings.TrimSpace(html) == "" {
		return "", errors.New("unavailable")
	}
	lic, err := s.planLicensee(ctx, userID, productID)
	if err != nil {
		return "", errors.New("unavailable")
	}
	return catalog.PersonalizePlanForApp(html, lic), nil
}

func (s *Service) PlanViewForUser(ctx context.Context, userID, productID string) (catalog.PlanView, error) {
	var html string
	err := s.DB.QueryRowContext(ctx, planHTMLForUserSQL, s.now(), productID, userID, userID).Scan(&html)
	if err != nil {
		return catalog.PlanView{}, errors.New("unavailable")
	}
	if strings.TrimSpace(html) == "" {
		return catalog.PlanView{}, errors.New("unavailable")
	}
	lic, err := s.planLicensee(ctx, userID, productID)
	if err != nil {
		return catalog.PlanView{}, errors.New("unavailable")
	}
	return catalog.BuildPlanView(html, lic)
}

const planLicenseeSQL = `
		SELECT COALESCE(dp.buyer_first_name, ''), COALESCE(dp.buyer_last_name, ''),
			COALESCE(NULLIF(dp.buyer_email, ''), u.email, ''), u.id
		FROM entitlements e
		JOIN users u ON u.id = ?
		LEFT JOIN delivery_proofs dp ON dp.order_id = e.order_id AND dp.product_code = e.product_id
		WHERE e.entitlement_type = 'purchased_program'
		  AND e.status = 'active'
		  AND (e.valid_until IS NULL OR e.valid_until > ?)
		  AND e.product_id = ?
		  AND (e.user_id = ? OR e.customer_id IN (SELECT id FROM customers WHERE user_id = ?))
		ORDER BY dp.ordered_at DESC
		LIMIT 1`

func (s *Service) planLicensee(ctx context.Context, userID, productID string) (catalog.PlanLicensee, error) {
	var lic catalog.PlanLicensee
	err := s.DB.QueryRowContext(ctx, planLicenseeSQL, userID, s.now(), productID, userID, userID).Scan(
		&lic.FirstName, &lic.LastName, &lic.Email, &lic.UserID,
	)
	if err != nil {
		return catalog.PlanLicensee{}, err
	}
	return lic, nil
}

func (s *Service) customer(ctx context.Context, email string) (customerID, userID string, err error) {
	var linked sql.NullString
	err = s.DB.QueryRowContext(ctx, `SELECT id, user_id FROM customers WHERE email_normalized = ?`, email).
		Scan(&customerID, &linked)
	if err == nil {
		if linked.Valid {
			userID = linked.String
		}
		return customerID, userID, nil
	}
	if !errors.Is(err, sql.ErrNoRows) {
		return "", "", err
	}
	customerID = uuid.Must(uuid.NewV7()).String()
	_, err = s.DB.ExecContext(ctx, `INSERT INTO customers (id, email, email_normalized) VALUES (?, ?, ?)`, customerID, email, email)
	return customerID, "", err
}

var errDuplicate = errors.New("duplicate event")

func (s *Service) record(ctx context.Context, payment gopay.Payment, orderID, status string) error {
	res, err := s.DB.ExecContext(ctx, `
		INSERT INTO payment_events (id, provider, external_event_id, order_id, event_type, processing_status, processed_at)
		VALUES (?, 'gopay', ?, ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(),
		fmtEvent(payment),
		orderID,
		payment.State,
		status,
		s.now())
	if err != nil {
		if strings.Contains(strings.ToLower(err.Error()), "duplicate") {
			return errDuplicate
		}
		return err
	}
	_ = res
	return nil
}

func fmtEvent(payment gopay.Payment) string {
	return strconv.FormatInt(payment.ID, 10) + ":" + payment.State
}

const programForOrderSQL = `
		SELECT e.product_id, COALESCE(p.plan_html, ''), COALESCE(p.plan_html_ru, ''),
			COALESCE(dp.buyer_first_name, ''), COALESCE(dp.buyer_last_name, ''),
			COALESCE(NULLIF(dp.buyer_email, ''), o.email)
		FROM orders o
		JOIN entitlements e ON e.order_id = o.id AND e.entitlement_type = 'purchased_program'
		JOIN products p ON p.id = e.product_id
		LEFT JOIN delivery_proofs dp ON dp.order_id = o.id
		WHERE o.id = ? AND o.payment_status = 'paid'
		  AND e.status = 'active' AND (e.valid_until IS NULL OR e.valid_until > ?)
		  AND p.plan_html IS NOT NULL
		LIMIT 1`

// Program is the web copy of the bought program.
type Program struct {
	HTML      string
	ProductID string
}

// ProgramForOrder opens the program from the personal link in the email.
func (s *Service) ProgramForOrder(ctx context.Context, orderID, sig, lang string) (Program, error) {
	if !ValidProgram(s.LinkSecret, orderID, sig) {
		return Program{}, errors.New("invalid link")
	}
	var out Program
	var russian string
	var lic catalog.PlanLicensee
	err := s.DB.QueryRowContext(ctx, programForOrderSQL, orderID, s.now()).Scan(
		&out.ProductID, &out.HTML, &russian, &lic.FirstName, &lic.LastName, &lic.Email)
	if err != nil {
		return Program{}, err
	}
	var links []catalog.PlanWebLink
	if russian != "" {
		if lang == "ru" {
			out.HTML = russian
			links = append(links, catalog.PlanWebLink{Label: "SK", URL: programLink(s.LinkSecret, orderID, "")})
		} else {
			links = append(links, catalog.PlanWebLink{Label: "RU", URL: programLink(s.LinkSecret, orderID, "ru")})
		}
	}
	out.HTML = catalog.PersonalizePlanForWeb(out.HTML, lic, links...)
	return out, nil
}

func (s *Service) RecordProgramOpened(ctx context.Context, orderID, productID, ip, userAgent string) {
	if s.Proof == nil {
		return
	}
	_ = s.Proof.RecordPlanOpenedOnWeb(ctx, orderID, productID, ip, userAgent)
}

// programURL is empty when the bought product has no program to read.
func (s *Service) programURL(ctx context.Context, orderID string) string {
	sig := SignProgram(s.LinkSecret, orderID)
	if _, err := s.ProgramForOrder(ctx, orderID, sig, ""); err != nil {
		return ""
	}
	return strings.TrimRight(s.PublicBaseURL, "/") + programLink(s.LinkSecret, orderID, "")
}

func (s *Service) sendReady(ctx context.Context, email, name, orderID string) {
	if s.Mail == nil {
		return
	}
	link := strings.TrimRight(s.PublicBaseURL, "/") + "/continue"
	msg := mail.PurchaseReady(name, orderID, link, s.programURL(ctx, orderID))
	msg.To = email
	var providerID string
	if withID, ok := s.Mail.(mail.ReturningID); ok {
		providerID, _ = withID.SendReturningID(ctx, msg)
	} else {
		_ = s.Mail.Send(ctx, msg)
	}
	if s.Proof != nil {
		_ = s.Proof.RecordConfirmationEmailSent(ctx, orderID, email, providerID)
	}
}

func (s *Service) RecordPlanAccess(ctx context.Context, userID, productID, ip, userAgent string) {
	if s.Proof == nil {
		return
	}
	device := strings.TrimSpace(userAgent)
	_ = s.Proof.RecordPlanAccessed(ctx, userID, productID, ip, userAgent, device)
}

func (s *Service) returnURL(raw string) (string, error) {
	if strings.TrimSpace(raw) == "" {
		return strings.TrimRight(s.PublicBaseURL, "/"), nil
	}
	parsed, err := url.Parse(raw)
	if err != nil || parsed.Scheme != "https" {
		return "", errors.New("invalid return url")
	}
	if !s.allowedReturnHost(parsed.Host) {
		return "", errors.New("invalid return url")
	}
	return raw, nil
}

func (s *Service) allowedReturnHost(host string) bool {
	host = strings.ToLower(strings.TrimSpace(host))
	if host == "" {
		return false
	}
	base, err := url.Parse(s.PublicBaseURL)
	if err == nil && strings.EqualFold(host, base.Host) {
		return true
	}
	for _, legacy := range s.LegacyReturnHosts {
		if strings.EqualFold(host, strings.TrimSpace(legacy)) {
			return true
		}
	}
	return false
}

func (s *Service) payView() paymentsettings.View {
	if s.PaySettings == nil || s.GoPay == nil {
		return paymentsettings.View{}
	}
	return s.PaySettings.View(s.GoPay.SandboxConfigured(), s.GoPay.ProductionConfigured())
}

func (s *Service) CheckoutPublicConfig() map[string]any {
	view := s.payView()
	return map[string]any{
		"test_mode": view.TestModeActive,
	}
}

func (s *Service) orderByGoPayRef(ctx context.Context, ref string) (
	orderID, productID, email, currency, status, storedRef, name string, amount int, env gopay.Environment, err error,
) {
	var envRaw string
	err = s.DB.QueryRowContext(ctx, `
		SELECT o.id, o.product_id, o.email, o.amount_minor, o.currency, o.payment_status,
			COALESCE(o.payment_provider_reference, ''), p.name, o.gopay_environment
		FROM orders o
		JOIN products p ON p.id = o.product_id
		WHERE o.payment_provider = 'gopay' AND o.payment_provider_reference = ?`, ref).
		Scan(&orderID, &productID, &email, &amount, &currency, &status, &storedRef, &name, &envRaw)
	if errors.Is(err, sql.ErrNoRows) {
		return "", "", "", "", "", "", "", 0, "", errUnknownPayment
	}
	if err != nil {
		return
	}
	env, err = gopay.ParseEnvironment(envRaw)
	return
}
