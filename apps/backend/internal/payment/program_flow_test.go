package payment

import (
	"context"
	"database/sql"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"fitness_challenge/backend/internal/catalog"
	"fitness_challenge/backend/internal/db"
	"fitness_challenge/backend/internal/deliveryproof"
	"fitness_challenge/backend/internal/entitlement"
	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/mail"

	_ "github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

type outbox struct{ sent []mail.Message }

func (o *outbox) Send(_ context.Context, msg mail.Message) error {
	o.sent = append(o.sent, msg)
	return nil
}

// Needs an empty throwaway database: PROGRAM_FLOW_TEST_DSN.
func TestProgramLinkFlow(t *testing.T) {
	dsn := os.Getenv("PROGRAM_FLOW_TEST_DSN")
	if dsn == "" {
		t.Skip("PROGRAM_FLOW_TEST_DSN is not set")
	}
	if !strings.Contains(dsn, "_test") {
		t.Fatal("PROGRAM_FLOW_TEST_DSN must name a test database")
	}
	ctx := context.Background()
	conn, err := sql.Open("mysql", dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = conn.Close() })
	if err := db.MigrateUp(conn); err != nil {
		t.Fatal(err)
	}
	plans := &catalog.Service{DB: conn, WebRoot: filepath.Join("..", "..", "..", "marketing")}
	if err := plans.BundleStoredPlans(ctx); err != nil {
		t.Fatal(err)
	}

	const productID = "01a2f3c0-7c11-7a11-9c01-000000000049"
	orderID := uuid.Must(uuid.NewV7()).String()
	customerID := uuid.Must(uuid.NewV7()).String()
	email := orderID + "@example.com"
	for _, step := range []struct {
		query string
		args  []any
	}{
		{`INSERT INTO customers (id, email, email_normalized) VALUES (?, ?, ?)`, []any{customerID, email, email}},
		{`INSERT INTO orders (id, customer_id, product_id, email, amount_minor, currency, payment_status, digital_content_consent, digital_content_consent_at)
			VALUES (?, ?, ?, ?, 2900, 'EUR', 'pending', 1, NOW())`, []any{orderID, customerID, productID, email}},
	} {
		if _, err := conn.ExecContext(ctx, step.query, step.args...); err != nil {
			t.Fatal(err)
		}
	}
	proof := &deliveryproof.Service{DB: conn}
	if err := proof.RecordOrder(ctx, deliveryproof.OrderSnapshot{
		OrderID: orderID, BuyerFirstName: "Eva", BuyerLastName: "Nová", BuyerEmail: email,
		ProductCode: productID, ProductName: "PROFESIONÁL", AmountMinor: 2900, Currency: "EUR",
		TermsAccepted: true, DigitalContentConsent: true,
	}); err != nil {
		t.Fatal(err)
	}
	box := &outbox{}
	svc := &Service{
		DB: conn, Entitlements: &entitlement.Service{DB: conn}, Proof: proof, Mail: box,
		LinkSecret: []byte("test key"), PublicBaseURL: "https://fitness.example",
	}
	mux := http.NewServeMux()
	mux.HandleFunc("GET "+ProgramPath, (&Handler{Service: svc}).Program)
	open := func(link string) *httptest.ResponseRecorder {
		out := httptest.NewRecorder()
		mux.ServeHTTP(out, httptest.NewRequest(http.MethodGet, link, nil))
		return out
	}
	link := programLink(svc.LinkSecret, orderID, "")
	if got := open(link); got.Code != http.StatusForbidden {
		t.Fatalf("an unpaid order opened the program: %d", got.Code)
	}

	pay := func(id int64, state string) {
		t.Helper()
		var status string
		if err := conn.QueryRowContext(ctx, `SELECT payment_status FROM orders WHERE id = ?`, orderID).Scan(&status); err != nil {
			t.Fatal(err)
		}
		if err := svc.applyPayment(ctx, gopay.Payment{ID: id, State: state, Amount: 2900, Currency: "EUR"},
			orderID, productID, email, "PROFESIONÁL", 2900, "EUR", status, gopay.Production); err != nil {
			t.Fatal(err)
		}
	}
	pay(77, "PAID")
	if len(box.sent) != 1 || !strings.Contains(box.sent[0].Text, svc.PublicBaseURL+link) {
		t.Fatalf("the purchase email must carry the personal link: %+v", box.sent)
	}
	slovak := open(link)
	if slovak.Code != http.StatusOK || !strings.Contains(slovak.Body.String(), "Licencované pre Eva Nová, "+email) ||
		!strings.Contains(slovak.Body.String(), "3. Ako sa skladá tréningový plán") {
		t.Fatalf("slovak program: %d", slovak.Code)
	}
	if strings.Contains(slovak.Body.String(), `href="/styles.css`) {
		t.Fatal("the program must carry its own styles")
	}
	if slovak.Header().Get("Cache-Control") != "private, no-store" {
		t.Fatal("the program must not be cached")
	}
	russian := open(programLink(svc.LinkSecret, orderID, "ru"))
	if russian.Code != http.StatusOK || !strings.Contains(russian.Body.String(), "3. Как строится тренировочный план") {
		t.Fatalf("russian program: %d", russian.Code)
	}
	if got := open(link + "0"); got.Code != http.StatusForbidden {
		t.Fatalf("a changed signature opened the program: %d", got.Code)
	}
	var opened int
	if err := conn.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM delivery_proof_events e JOIN delivery_proofs p ON p.id = e.delivery_proof_id
		WHERE p.order_id = ? AND e.event_type = ?`, orderID, deliveryproof.EventPlanOpenedOnWeb).Scan(&opened); err != nil {
		t.Fatal(err)
	}
	if opened != 1 {
		t.Fatalf("%d opening events, want one a day", opened)
	}

	pay(77, "REFUNDED")
	if got := open(link); got.Code != http.StatusForbidden {
		t.Fatalf("a refunded order opened the program: %d", got.Code)
	}
}
