package auth

import "testing"

func TestClaimKind(t *testing.T) {
	if claimKind("", "shell", 0) != claimSignIn {
		t.Fatal("a signed-out phone signs into the purchase account")
	}
	if claimKind("app", "", 0) != claimAttach || claimKind("app", "app", 0) != claimAttach {
		t.Fatal("the purchase email joins the signed-in account")
	}
	if claimKind("app", "shell", 0) != claimAbsorb {
		t.Fatal("an unused purchase account folds into the signed-in account")
	}
	if claimKind("app", "used", 1) != claimReject {
		t.Fatal("a purchase email that already signs in cannot be taken by a second account")
	}
}
