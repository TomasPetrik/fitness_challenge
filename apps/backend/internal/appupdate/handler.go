package appupdate

import (
	"context"
	"net/http"
	"strconv"

	"fitness_challenge/backend/internal/accesspreview"
	"fitness_challenge/backend/internal/httpapi"
)

type ModeSource interface {
	ForRequest(r *http.Request) string
	DecisionFor(r *http.Request) accesspreview.Decision
}

type CatalogEpochSource interface {
	CatalogEpoch(context.Context) (int64, error)
}

type Handler struct {
	Service *Service
	Access  ModeSource
	Catalog CatalogEpochSource
}

func (h *Handler) Config(w http.ResponseWriter, r *http.Request) {
	platform := r.URL.Query().Get("platform")
	if platform == "" {
		if value, ok := r.Context().Value(httpapi.CtxPlatform).(string); ok {
			platform = value
		}
	}
	build, _ := strconv.Atoi(r.URL.Query().Get("build"))
	if build == 0 {
		if value, ok := r.Context().Value(httpapi.CtxBuild).(int); ok {
			build = value
		}
	}
	access := map[string]any{"forced": false}
	if h.Access != nil {
		decision := h.Access.DecisionFor(r)
		access["forced"] = decision.Forced
		if decision.Forced {
			access["mode"] = decision.Mode
		}
	}
	body := map[string]any{
		"update": h.Service.Evaluate(platform, build),
		"access": access,
	}
	if h.Catalog != nil {
		if epoch, err := h.Catalog.CatalogEpoch(r.Context()); err == nil {
			body["catalog_epoch"] = epoch
		}
	}
	httpapi.WriteJSON(w, http.StatusOK, body)
}

func Middleware(svc *Service) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			path := r.URL.Path
			if path == "/healthz" || path == "/api/v1/app/config" || len(path) >= 6 && path[:6] == "/admin" {
				next.ServeHTTP(w, r)
				return
			}
			platform, _ := r.Context().Value(httpapi.CtxPlatform).(string)
			build, _ := r.Context().Value(httpapi.CtxBuild).(int)
			update := svc.Evaluate(platform, build)
			if update.Status == "required" {
				httpapi.WriteJSON(w, http.StatusUpgradeRequired, map[string]any{
					"error":  map[string]string{"code": "app_update_required", "message": update.Message},
					"update": update,
				})
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}
