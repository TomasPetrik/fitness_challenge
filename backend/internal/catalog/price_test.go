package catalog

import "testing"

func TestParseEUR(t *testing.T) {
	cases := map[string]int{
		"29":    2900,
		"29.00": 2900,
		"29,99": 2999,
		"0.5":   50,
	}
	for raw, want := range cases {
		got, err := ParseEUR(raw)
		if err != nil || got != want {
			t.Fatalf("%s: got %d %v", raw, got, err)
		}
	}
	if _, err := ParseEUR("29.999"); err == nil {
		t.Fatal("three decimals should fail")
	}
	if _, err := ParseEUR("-1"); err == nil {
		t.Fatal("negative should fail")
	}
}
