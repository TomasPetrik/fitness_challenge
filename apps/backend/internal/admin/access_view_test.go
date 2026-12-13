package admin

import (
	"testing"

	"fitness_challenge/backend/internal/accesspreview"
)

func TestAccessViewShowsRealEntitlementAndTheForce(t *testing.T) {
	view := accessViewFrom(accesspreview.PictureOf("", "", accesspreview.Premium, false))
	if view.Real != "Free" || view.Forced != "Premium · global" {
		t.Fatalf("global premium: %+v", view)
	}
	left := accessViewFrom(accesspreview.PictureOf("", "", accesspreview.Free, true))
	if left.Real != "Premium" || left.Forced != "Not forced" {
		t.Fatalf("global free: %+v", left)
	}
	paid := accessViewFrom(accesspreview.PictureOf(accesspreview.Free, "", accesspreview.Premium, true))
	if paid.Real != "Premium" || paid.Forced != "Free · this device" {
		t.Fatalf("device forces free: %+v", paid)
	}
}
