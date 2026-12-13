package catalog

import "testing"

func TestValidateProductRules(t *testing.T) {
	t.Parallel()
	if err := ValidateProductRules(KindPlan, "", ""); err != nil {
		t.Fatal(err)
	}
	if err := ValidateProductRules(KindUpgrade, "", "plan-id"); err != nil {
		t.Fatal(err)
	}
	if err := ValidateProductRules(KindSubscription, PeriodMonth, ""); err != nil {
		t.Fatal(err)
	}
	if err := ValidateProductRules(KindSubscription, "", ""); err == nil {
		t.Fatal("expected period required")
	}
	if err := ValidateProductRules(KindUpgrade, "", ""); err == nil {
		t.Fatal("expected upgrade base")
	}
}

func TestWebCheckoutAllowed(t *testing.T) {
	t.Parallel()
	if !WebCheckoutAllowed(KindPlan) || !WebCheckoutAllowed(KindUpgrade) {
		t.Fatal("plan and upgrade allowed on web")
	}
	if WebCheckoutAllowed(KindSubscription) {
		t.Fatal("subscription not on web")
	}
}