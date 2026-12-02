package admin

import (
	"bytes"
	"io"
	"net/http"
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

func (h *Handler) ProductCreate(w http.ResponseWriter, r *http.Request) {
	in, file, ok := h.productForm(w, r)
	if !ok {
		return
	}
	id, err := h.Catalog.Create(r.Context(), in)
	if err != nil {
		http.Error(w, "could not create product", http.StatusBadRequest)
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
		http.Error(w, "could not save product", http.StatusBadRequest)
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
	return catalog.SaveInput{
		Name:            name,
		Description:     r.FormValue("description"),
		PriceMinor:      price,
		IncludesPremium: r.FormValue("includes_premium") == "1",
		Active:          r.FormValue("is_active") == "1",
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
	_ = h.Tmpl.ExecuteTemplate(w, "products.html", map[string]any{
		"Products": rows,
		"Selected": selected,
		"CSRF":     csrfFrom(r),
		"Price":    priceOf(selected),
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
