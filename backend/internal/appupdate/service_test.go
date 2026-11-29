package appupdate

import "testing"

func TestEvaluate(t *testing.T) {
	policy := Policy{MinSupportedBuild: 5, LatestBuild: 9, UpdateURL: "https://example.test/app"}

	required := Evaluate(policy, 4)
	if required.Status != "required" {
		t.Fatalf("build below minimum: got %s", required.Status)
	}
	if required.Message == "" || required.UpdateURL == "" {
		t.Fatalf("required update must carry a message and url: %+v", required)
	}

	recommended := Evaluate(policy, 7)
	if recommended.Status != "recommended" {
		t.Fatalf("build below latest: got %s", recommended.Status)
	}

	current := Evaluate(policy, 9)
	if current.Status != "none" {
		t.Fatalf("current build: got %s", current.Status)
	}

	unset := Evaluate(Policy{}, 1)
	if unset.Status != "none" {
		t.Fatalf("unset policy must not block: got %s", unset.Status)
	}
}
