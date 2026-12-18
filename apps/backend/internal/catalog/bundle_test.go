package catalog

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestBundlePlanHTMLInlinesCSSAndLogo(t *testing.T) {
	webRoot := filepath.Join("..", "..", "..", "marketing")
	raw, err := os.ReadFile(filepath.Join(webRoot, "plan-profesional-2.html"))
	if err != nil {
		t.Fatal(err)
	}
	out, err := BundlePlanHTML(string(raw), webRoot)
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(out, `/styles.css`) {
		t.Fatal("stylesheet link should be removed")
	}
	if !strings.Contains(out, planBundledAttr) {
		t.Fatal("missing bundled marker")
	}
	if strings.Contains(string(raw), `src="/logo-v1.png"`) && !strings.Contains(out, "data:image/png;base64,") {
		t.Fatal("logo should be inlined")
	}
	if !strings.Contains(out, ".bg-surface") {
		t.Fatal("tailwind css should be inlined")
	}
}