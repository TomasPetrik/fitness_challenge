package payment

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"strconv"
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
