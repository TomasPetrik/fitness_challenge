package payment

import "testing"

func TestReturnURLAllowsPrimaryAndLegacyHosts(t *testing.T) {
	svc := &Service{
		PublicBaseURL:     "https://fitness.petrixon.com",
		LegacyReturnHosts: []string{"vorkaut.com", "www.vorkaut.com"},
	}
	primary, err := svc.returnURL("https://fitness.petrixon.com/payment/success.html")
	if err != nil || primary != "https://fitness.petrixon.com/payment/success.html" {
		t.Fatalf("primary return url: %q err=%v", primary, err)
	}
	legacy, err := svc.returnURL("https://vorkaut.com/payment/success.html")
	if err != nil || legacy != "https://vorkaut.com/payment/success.html" {
		t.Fatalf("legacy return url: %q err=%v", legacy, err)
	}
	if _, err := svc.returnURL("https://evil.example/success"); err == nil {
		t.Fatal("unexpected host must be rejected")
	}
}