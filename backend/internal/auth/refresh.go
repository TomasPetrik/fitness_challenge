package auth

import "time"

type refreshKind int

const (
	refreshMissing refreshKind = iota
	refreshExpired
	refreshReuse
	refreshOK
)

func classifyRefresh(found bool, revoked bool, expires, now time.Time) refreshKind {
	if !found {
		return refreshMissing
	}
	if revoked {
		return refreshReuse
	}
	if !expires.After(now) {
		return refreshExpired
	}
	return refreshOK
}
