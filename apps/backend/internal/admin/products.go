package admin

import (
	"bytes"
	"io"
	"net/http"
	"strconv"
	"strings"

	"fitness_challenge/backend/internal/catalog"
	"fitness_challenge/backend/internal/httpapi"
)

func (h *Handler) ProductsGet(w http.ResponseWriter, r *http.Request) {
	h.renderProducts(w, r, "")
}

func (h *Handler) ProductDetail(w http.ResponseWriter, r *http.Request) {
	h.renderProducts(w, r, r.PathValue("id"))
}

func (h *Handler) ProductPreview(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	item, err := h.Catalog.Get(r.Context(), id)
	if err != nil {
		http.NotFound(w, r)
		return
	}
	html := strings.TrimSpace(item.PlanHTML)
	if html == "" {
		http.NotFound(w, r)
		return
	}
	rendered, err := h.Catalog.RenderPlanHTML(html)
	if err != nil {
		http.Error(w, "could not render plan", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	_, _ = io.WriteString(w, rendered)
}

func (h *Handler) ProductCreate(w http.ResponseWriter, r *http.Request) {
	in, file, ok := h.productForm(w, r)
	if !ok {
		return
	}
	id, err := h.Catalog.Create(r.Context(), in)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if file != nil {
		if err := h.Catalog.SavePDF(r.Context(), id, file, in.AdminID, in.IP); err != nil {
			http.Error(w, "could not store pdf", http.StatusBadRequest)
			return
		}
	}
	http.Redirect(w, r, "/admin/products/"+id, http.StatusSeeOther)
}

func (h *Handler) ProductUpdate(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	in, file, ok := h.productForm(w, r)
	if !ok {
		return
	}
	if err := h.Catalog.Update(r.Context(), id, in); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if file != nil {
		if err := h.Catalog.SavePDF(r.Context(), id, file, in.AdminID, in.IP); err != nil {
			http.Error(w, "could not store pdf", http.StatusBadRequest)
			return
		}
	}
	http.Redirect(w, r, "/admin/products/"+id, http.StatusSeeOther)
}

func (h *Handler) productForm(w http.ResponseWriter, r *http.Request) (catalog.SaveInput, io.Reader, bool) {
	if err := r.ParseMultipartForm(21 << 20); err != nil {
		http.Error(w, "invalid form", http.StatusBadRequest)
		return catalog.SaveInput{}, nil, false
	}
	if r.FormValue("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return catalog.SaveInput{}, nil, false
	}
	name := strings.TrimSpace(r.FormValue("name"))
	if name == "" || len(name) > 200 {
		http.Error(w, "name", http.StatusBadRequest)
		return catalog.SaveInput{}, nil, false
	}
	price, err := catalog.ParseEUR(r.FormValue("price"))
	if err != nil {
		http.Error(w, "price", http.StatusBadRequest)
		return catalog.SaveInput{}, nil, false
	}
	var pdf io.Reader
	file, header, err := r.FormFile("pdf")
	if err == nil {
		defer file.Close()
		if !strings.HasSuffix(strings.ToLower(header.Filename), ".pdf") {
			http.Error(w, "pdf", http.StatusBadRequest)
			return catalog.SaveInput{}, nil, false
		}
		data, err := io.ReadAll(io.LimitReader(file, 20<<20+1))
		if err != nil || len(data) > 20<<20 || !bytes.HasPrefix(data, []byte("%PDF-")) {
			http.Error(w, "pdf", http.StatusBadRequest)
			return catalog.SaveInput{}, nil, false
		}
		pdf = bytes.NewReader(data)
	}
	label, ok := formText(w, r.FormValue("card_label"), "label", 80)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	subtitle, ok := formText(w, r.FormValue("subtitle"), "subtitle", 200)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	point1, ok := formText(w, r.FormValue("point_1"), "point", 200)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	point2, ok := formText(w, r.FormValue("point_2"), "point", 200)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	point3, ok := formText(w, r.FormValue("point_3"), "point", 200)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	priceSuffix, ok := formText(w, r.FormValue("price_suffix"), "price_suffix", 40)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	buttonLabel, ok := formText(w, r.FormValue("button_label"), "button", 80)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	footnote, ok := formText(w, r.FormValue("footnote"), "footnote", 300)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	sortOrder, ok := formSort(w, r.FormValue("sort_order"))
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	planSlug, err := catalog.NormalizePlanSlug(r.FormValue("plan_slug"))
	if err != nil {
		http.Error(w, "plan slug", http.StatusBadRequest)
		return catalog.SaveInput{}, nil, false
	}
	planHTML := r.FormValue("plan_html")
	if err := catalog.ValidatePlanHTMLForForm(planHTML); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return catalog.SaveInput{}, nil, false
	}
	kind := strings.TrimSpace(r.FormValue("product_kind"))
	period := strings.TrimSpace(r.FormValue("subscription_period"))
	upgradeRequires := strings.TrimSpace(r.FormValue("upgrade_requires_product_id"))
	appleID, ok := formText(w, r.FormValue("apple_product_id"), "apple product id", 128)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	googleID, ok := formText(w, r.FormValue("google_product_id"), "google product id", 128)
	if !ok {
		return catalog.SaveInput{}, nil, false
	}
	includesPremium := r.FormValue("includes_premium") == "1"
	if kind == catalog.KindSubscription {
		includesPremium = true
	}
	return catalog.SaveInput{
		Name:            name,
		Description:     r.FormValue("description"),
		CardLabel:       label,
		Subtitle:        subtitle,
		Point1:          point1,
		Point2:          point2,
		Point3:          point3,
		PriceSuffix:     priceSuffix,
		ButtonLabel:     buttonLabel,
		Footnote:        footnote,
		PlanSlug:        planSlug,
		PlanHTML:        planHTML,
		PriceMinor:      price,
		IncludesPremium: includesPremium,
		Featured:        r.FormValue("is_featured") == "1",
		Active:          r.FormValue("is_active") == "1",
		SortOrder:       sortOrder,
		Kind:            kind,
		SubscriptionPeriod:    period,
		UpgradeRequiresID:     upgradeRequires,
		AppleProductID:        appleID,
		GoogleProductID:       googleID,
		AdminID:         adminIDFrom(r),
		IP:              httpapi.ClientIP(r),
	}, pdf, true
}

func (h *Handler) renderProducts(w http.ResponseWriter, r *http.Request, id string) {
	list, err := h.Catalog.List(r.Context())
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	rows := make([]productRow, 0, len(list))
	for _, item := range list {
		rows = append(rows, productRow{Product: item, PriceLabel: catalog.FormatEUR(item.PriceMinor)})
	}
	var selected *catalog.Product
	if id != "" {
		item, err := h.Catalog.Get(r.Context(), id)
		if err != nil {
			http.NotFound(w, r)
			return
		}
		selected = &item
	}
	tab := r.URL.Query().Get("tab")
	if tab != "preview" {
		tab = "content"
	}
	var previewHTML string
	if selected != nil && tab == "preview" && strings.TrimSpace(selected.PlanHTML) != "" {
		rendered, err := h.Catalog.RenderPlanHTML(selected.PlanHTML)
		if err != nil {
			http.Error(w, "could not render plan preview", http.StatusInternalServerError)
			return
		}
		previewHTML = rendered
	}
	planChoices := make([]productRow, 0, len(rows))
	for _, row := range rows {
		if row.Kind == catalog.KindPlan {
			planChoices = append(planChoices, row)
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "products.html", map[string]any{
		"Products":    rows,
		"PlanChoices": planChoices,
		"Selected":    selected,
		"CSRF":        csrfFrom(r),
		"Price":       priceOf(selected),
		"Tab":         tab,
		"PreviewHTML": previewHTML,
	})
}

type productRow struct {
	catalog.Product
	PriceLabel string
}

func priceOf(item *catalog.Product) string {
	if item == nil {
		return ""
	}
	return catalog.FormatEUR(item.PriceMinor)
}

func formText(w http.ResponseWriter, raw, field string, max int) (string, bool) {
	value := strings.TrimSpace(raw)
	if len([]rune(value)) > max {
		http.Error(w, field, http.StatusBadRequest)
		return "", false
	}
	return value, true
}

func formSort(w http.ResponseWriter, raw string) (int, bool) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return 0, true
	}
	n, err := strconv.Atoi(raw)
	if err != nil || n < 0 || n > 999 {
		http.Error(w, "order", http.StatusBadRequest)
		return 0, false
	}
	return n, true
}
