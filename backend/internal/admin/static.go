package admin

import (
	"embed"
	"io/fs"
	"net/http"
)

//go:embed static/plan_preview
var planPreviewRoot embed.FS

// PlanPreviewFileServer serves the Flutter web build at /admin/plan-preview/.
func PlanPreviewFileServer() (http.Handler, error) {
	sub, err := fs.Sub(planPreviewRoot, "static/plan_preview")
	if err != nil {
		return nil, err
	}
	files := http.StripPrefix("/admin/plan-preview/", http.FileServer(http.FS(sub)))
	return planPreviewEmbedHeaders(files), nil
}

// planPreviewEmbedHeaders allows same-origin iframe embedding in the admin console.
// Plan content is pushed via postMessage from the authenticated parent page.
func planPreviewEmbedHeaders(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Frame-Options", "SAMEORIGIN")
		w.Header().Set("Content-Security-Policy", "frame-ancestors 'self'")
		w.Header().Set("Cache-Control", "no-cache")
		next.ServeHTTP(w, r)
	})
}