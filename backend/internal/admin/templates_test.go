package admin

import "testing"

func TestTemplatesParse(t *testing.T) {
	if _, err := LoadTemplates(); err != nil {
		t.Fatal(err)
	}
}
