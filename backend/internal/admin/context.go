package admin

import "context"

type ctxKey string

const (
	ctxAdminID ctxKey = "admin_id"
	ctxCSRF    ctxKey = "csrf"
)

func withAdmin(ctx context.Context, adminID, csrf string) context.Context {
	ctx = context.WithValue(ctx, ctxAdminID, adminID)
	return context.WithValue(ctx, ctxCSRF, csrf)
}
