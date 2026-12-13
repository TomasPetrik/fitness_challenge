package appupdate

import "testing"

func TestEvaluate(t *testing.T) {
	policy := Policy{MinSupportedBuild: 5, LatestBuild: 9, UpdateURL: "https://example.test/app"}

	required := Evaluate(policy, 4)
	if required.Status != "required" {
		t.Fatalf("build below minimum: got %s", required.Status)
	}
	if required.UpdateURL == "" {
		t.Fatalf("required update must carry a url: %+v", required)
	}
	if required.Message != "" {
		t.Fatalf("an empty console note must stay empty: %+v", required)
	}
	noted := Evaluate(Policy{
		MinSupportedBuild: 5,
		LatestBuild:       9,
		UpdateURL:         "https://example.test/app",
		Message:           "New timer",
	}, 4)
	if noted.Message != "New timer" {
		t.Fatalf("console note: %+v", noted)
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

	named := Evaluate(Policy{LatestBuild: 9, LatestVersion: "1.0.2"}, 1)
	if named.LatestVersion != "1.0.2" {
		t.Fatalf("latest version: %+v", named)
	}
}

func TestNormalizeLatestVersion(t *testing.T) {
	version, err := NormalizeLatestVersion(" 1.0.2 ")
	if err != nil || version != "1.0.2" {
		t.Fatalf("got %q %v", version, err)
	}
	if _, err := NormalizeLatestVersion(""); err == nil {
		t.Fatal("empty version must be rejected")
	}
	if _, err := NormalizeLatestVersion("1.0.2-beta"); err == nil {
		t.Fatal("suffix must be rejected")
	}
}
