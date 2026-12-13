package gopay

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestCreateAndFetch(t *testing.T) {
	var server *httptest.Server
	server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/oauth2/token":
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(`{"access_token":"tok","expires_in":1800}`))
		case "/payments/payment":
			if r.Header.Get("Authorization") != "Bearer tok" {
				t.Errorf("auth %s", r.Header.Get("Authorization"))
			}
			_, _ = w.Write([]byte(`{"id":42,"order_number":"order-1","state":"CREATED","amount":2900,"currency":"EUR","gw_url":"` + server.URL + `/pay"}`))
		case "/payments/payment/42":
			_, _ = w.Write([]byte(`{"id":42,"order_number":"order-1","state":"PAID","amount":2900,"currency":"EUR"}`))
		default:
			http.NotFound(w, r)
		}
	}))
	defer server.Close()
	client := &Client{GatewayURL: server.URL, GoID: "1", ClientID: "id", ClientSecret: "secret", HTTP: server.Client()}
	created, err := client.Create(context.Background(), "order-1", "jan@gmail.com", "Plan", server.URL+"/back", server.URL+"/hook", 2900, "EUR")
	if err != nil || created.GatewayURL == "" || created.ID != 42 {
		t.Fatalf("create: %+v %v", created, err)
	}
	got, err := client.Payment(context.Background(), 42)
	if err != nil || got.State != "PAID" || got.Amount != 2900 {
		t.Fatalf("payment: %+v %v", got, err)
	}
}
