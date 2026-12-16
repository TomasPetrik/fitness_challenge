package admin

import (
	"net/http"

	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/paymentsettings"
)

func (h *Handler) Payments(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodPost {
		h.paymentsPost(w, r)
		return
	}
	ctx := r.Context()
	failed := h.events(ctx, "failed")
	processed := h.events(ctx, "processed")
	pending := h.events(ctx, "pending")
	refunds := h.refundedEntitlements(ctx)
	view := paymentsettings.View{}
	if h.PaySettings != nil && h.GoPay != nil {
		view = h.PaySettings.View(h.GoPay.SandboxConfigured(), h.GoPay.ProductionConfigured())
	}
	_ = h.Tmpl.ExecuteTemplate(w, "payments.html", map[string]any{
		"Failed": failed, "Pending": pending, "Processed": processed, "Refunds": refunds,
		"Pay": view, "CSRF": csrfFrom(r),
	})
}

func (h *Handler) paymentsPost(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	if h.PaySettings == nil || h.GoPay == nil {
		http.Error(w, "payments unavailable", http.StatusServiceUnavailable)
		return
	}
	ctx := r.Context()
	sandboxConfigured := h.GoPay.SandboxConfigured()
	before := h.PaySettings.View(sandboxConfigured, h.GoPay.ProductionConfigured())

	enabled := r.Form.Get("sandbox_payments_enabled") == "1"
	if err := h.PaySettings.SetSandboxPaymentsEnabled(ctx, enabled, sandboxConfigured); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if enabled {
		env := r.Form.Get("create_environment")
		if env == "" {
			env = string(gopay.Production)
		}
		parsed, err := gopay.ParseEnvironment(env)
		if err != nil {
			http.Error(w, "environment", http.StatusBadRequest)
			return
		}
		if err := h.PaySettings.SetCreateEnvironment(ctx, parsed, sandboxConfigured); err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
			return
		}
	}

	after := h.PaySettings.View(sandboxConfigured, h.GoPay.ProductionConfigured())
	if before.SandboxPaymentsEnabled != after.SandboxPaymentsEnabled {
		h.audit(r, "gopay.sandbox_flag", "payment_settings", "1", map[string]string{
			"from": boolLabel(before.SandboxPaymentsEnabled),
			"to":   boolLabel(after.SandboxPaymentsEnabled),
		})
	}
	if before.ActiveEnvironment != after.ActiveEnvironment {
		h.audit(r, "gopay.environment", "payment_settings", "1", map[string]string{
			"from": string(before.ActiveEnvironment),
			"to":   string(after.ActiveEnvironment),
		})
	}
	http.Redirect(w, r, "/admin/payments", http.StatusSeeOther)
}

func boolLabel(value bool) string {
	if value {
		return "true"
	}
	return "false"
}