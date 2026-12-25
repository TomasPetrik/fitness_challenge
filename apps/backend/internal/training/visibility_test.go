package training

import "testing"

func TestVisibleScopeGuestSeesNothing(t *testing.T) {
	scope, args := visibleScope("")
	if scope != `1 = 0` || len(args) != 0 {
		t.Fatalf("scope=%s args=%#v", scope, args)
	}
}

func TestVisibleScopeUsesOnlyTheUser(t *testing.T) {
	scope, args := visibleScope("user-1")
	if scope != `user_id = ?` {
		t.Fatalf("scope=%s", scope)
	}
	if len(args) != 1 || args[0] != "user-1" {
		t.Fatalf("args=%#v", args)
	}
}
