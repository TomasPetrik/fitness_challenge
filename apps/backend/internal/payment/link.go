package payment

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"net/url"
	"strconv"
	"strings"
	"time"
)

func SignDownload(secret []byte, orderID string, exp time.Time) string {
	mac := hmac.New(sha256.New, secret)
	_, _ = mac.Write([]byte(orderID + "." + strconv.FormatInt(exp.Unix(), 10)))
	return hex.EncodeToString(mac.Sum(nil))
}

func ValidDownload(secret []byte, orderID, expRaw, sig string, now time.Time) bool {
	expUnix, err := strconv.ParseInt(expRaw, 10, 64)
	if err != nil || sig == "" {
		return false
	}
	exp := time.Unix(expUnix, 0).UTC()
	if !exp.After(now) {
		return false
	}
	want := SignDownload(secret, orderID, exp)
	return hmac.Equal([]byte(want), []byte(sig))
}

// ProgramPath serves the program a buyer opens from the purchase email.
const ProgramPath = "/api/v1/orders/{id}/program"

// SignProgram has no expiry. The order must stay paid and its entitlement
// active, so a refund closes the link.
func SignProgram(secret []byte, orderID string) string {
	mac := hmac.New(sha256.New, secret)
	_, _ = mac.Write([]byte("program." + orderID))
	return hex.EncodeToString(mac.Sum(nil))
}

func ValidProgram(secret []byte, orderID, sig string) bool {
	return len(secret) > 0 && hmac.Equal([]byte(SignProgram(secret, orderID)), []byte(sig))
}

// programLink is relative to the host, so the language switch works anywhere.
func programLink(secret []byte, orderID, lang string) string {
	link := strings.Replace(ProgramPath, "{id}", url.PathEscape(orderID), 1) + "?sig=" + SignProgram(secret, orderID)
	if lang != "" {
		link += "&lang=" + lang
	}
	return link
}
