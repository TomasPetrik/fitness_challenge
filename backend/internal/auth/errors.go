package auth

import "errors"

var (
	errInvalidEmail    = errors.New("invalid email")
	errInvalidPassword = errors.New("invalid password")
	errInvalidCode     = errors.New("invalid code")
	errExpiredCode     = errors.New("expired code")
	errTooManyAttempts = errors.New("too many attempts")
	errRateLimited     = errors.New("rate limited")
	errCredentials     = errors.New("invalid credentials")
	errBlocked         = errors.New("account blocked")
	errUnverified      = errors.New("email not verified")
	errLinkConflict    = errors.New("customer already linked")
	errNotConfigured   = errors.New("auth not configured")
	errNotFound        = errors.New("not found")
)
