package training

import (
	"strings"
	"testing"
)

func TestVisibleScopeGuestDeviceOnly(t *testing.T) {
	scope, args := visibleScope("dev-1", "", "")
	if scope != `device_id = ?` || len(args) != 1 || args[0] != "dev-1" {
		t.Fatalf("scope=%s args=%#v", scope, args)
	}
}

func TestVisibleScopeSignedInUserDoesNotIncludeBareDevice(t *testing.T) {
	scope, args := visibleScope("dev-1", "", "user-1")
	if !strings.Contains(scope, `user_id = ?`) {
		t.Fatalf("scope=%s", scope)
	}
	if strings.Contains(scope, `device_id = ?`) {
		t.Fatalf("bare device_id must not appear: %s", scope)
	}
	if len(args) != 1 || args[0] != "user-1" {
		t.Fatalf("args=%#v", args)
	}
}