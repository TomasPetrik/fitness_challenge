package admin

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	"fitness_challenge/backend/internal/catalog"
)

func TestProductPlanViewFromHTML(t *testing.T) {
	_, file, _, ok := runtime.Caller(0)
	if !ok {
		t.Fatal("caller")
	}
	webRoot := filepath.Join(filepath.Dir(file), "..", "..", "..", "marketing")
	raw, err := os.ReadFile(filepath.Join(webRoot, "plan-profesional-2.html"))
	if err != nil {
		t.Fatal(err)
	}

	h := &Handler{}
	body, err := json.Marshal(planViewRequest{PlanHTML: string(raw)})
	if err != nil {
		t.Fatal(err)
	}
	req := httptest.NewRequest(http.MethodPost, "/admin/products/test/plan-view", bytes.NewReader(body))
	req.SetPathValue("id", "test")
	rec := httptest.NewRecorder()

	h.ProductPlanView(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("status %d body %s", rec.Code, rec.Body.String())
	}
	var view catalog.PlanView
	if err := json.NewDecoder(rec.Body).Decode(&view); err != nil {
		t.Fatal(err)
	}
	if len(view.Pages) == 0 {
		t.Fatal("expected pages")
	}
}