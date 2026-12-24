package admin

import "testing"

func TestRevokeSessionsForDeviceKey(t *testing.T) {
	query, args, err := revokeSessionsForDeviceKey("user-1", "device:dev-1")
	if err != nil {
		t.Fatal(err)
	}
	if query == "" || len(args) != 3 || args[0] != "user-1" {
		t.Fatalf("args = %#v", args)
	}
	_, _, err = revokeSessionsForDeviceKey("user-1", "anon:iphone|ios")
	if err != nil {
		t.Fatal(err)
	}
	if _, _, err := revokeSessionsForDeviceKey("user-1", "bad"); err == nil {
		t.Fatal("expected invalid device_key")
	}
}