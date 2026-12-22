package iap

import "time"

// AppleTransaction is the decoded App Store signed transaction payload.
type AppleTransaction struct {
	TransactionID         string `json:"transactionId"`
	OriginalTransactionID string `json:"originalTransactionId"`
	BundleID              string `json:"bundleId"`
	ProductID             string `json:"productId"`
	Type                  string `json:"type"`
	Environment           string `json:"environment"`
	AppAccountToken       string `json:"appAccountToken"`
	PurchaseDate          int64  `json:"purchaseDate"`
	OriginalPurchaseDate  int64  `json:"originalPurchaseDate"`
	ExpiresDate           int64  `json:"expiresDate"`
	RevocationDate        int64  `json:"revocationDate"`
	SignedDate            int64  `json:"signedDate"`
	RevocationReason      *int   `json:"revocationReason"`
}

// AppleRenewal is the decoded signed renewal info payload.
type AppleRenewal struct {
	OriginalTransactionID  string `json:"originalTransactionId"`
	AutoRenewProductID     string `json:"autoRenewProductId"`
	ProductID              string `json:"productId"`
	AutoRenewStatus        int    `json:"autoRenewStatus"`
	Environment            string `json:"environment"`
	SignedDate             int64  `json:"signedDate"`
	GracePeriodExpiresDate int64  `json:"gracePeriodExpiresDate"`
}

// AppleNotification is the decoded App Store Server Notification V2 payload.
type AppleNotification struct {
	NotificationType string                `json:"notificationType"`
	Subtype          string                `json:"subtype"`
	NotificationUUID string                `json:"notificationUUID"`
	SignedDate       int64                 `json:"signedDate"`
	Data             AppleNotificationData `json:"data"`
	Summary          map[string]any        `json:"summary"`
}

type AppleNotificationData struct {
	AppAppleID            int64  `json:"appAppleId"`
	BundleID              string `json:"bundleId"`
	BundleVersion         string `json:"bundleVersion"`
	Environment           string `json:"environment"`
	SignedTransactionInfo string `json:"signedTransactionInfo"`
	SignedRenewalInfo     string `json:"signedRenewalInfo"`
	Status                int    `json:"status"`
}

func millisTime(ms int64) *time.Time {
	if ms <= 0 {
		return nil
	}
	value := time.UnixMilli(ms).UTC()
	return &value
}

func millisOrNow(ms int64, now time.Time) time.Time {
	if ms <= 0 {
		return now
	}
	return time.UnixMilli(ms).UTC()
}
