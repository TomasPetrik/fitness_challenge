package mail

import (
	"fmt"
	"html"
	"strings"
)

const (
	KindVerification  = "verification_code"
	KindPasswordReset = "password_reset"
	KindPurchase      = "purchase_ready"
	KindManual        = "manual"
)

func VerificationCode(code string, minutes int) Message {
	text := fmt.Sprintf(`Hello,

Your Vorkaut verification code is:

%s

This code expires in %d minutes.

If you did not request this code, you can safely ignore this email.

Vorkaut Team
`, code, minutes)
	html := fmt.Sprintf(`<!DOCTYPE html>
<html><body style="font-family:sans-serif;line-height:1.5;color:#111">
<p>Hello,</p>
<p>Your Vorkaut verification code is:</p>
<p style="font-size:32px;letter-spacing:6px;font-weight:700">%s</p>
<p>This code expires in %d minutes.</p>
<p>If you did not request this code, you can safely ignore this email.</p>
<p>Vorkaut Team</p>
</body></html>`, code, minutes)
	return Message{
		Kind:    KindVerification,
		Subject: "Your Vorkaut verification code",
		Text:    text,
		HTML:    html,
	}
}

func PasswordReset(link string, minutes int) Message {
	text := fmt.Sprintf(`Hello,

Reset your Vorkaut password with this link:

%s

This link expires in %d minutes and can be used once.

If you did not ask to reset your password, you can safely ignore this email.

Vorkaut Team
`, link, minutes)
	html := fmt.Sprintf(`<!DOCTYPE html>
<html><body style="font-family:sans-serif;line-height:1.5;color:#111">
<p>Hello,</p>
<p>Reset your Vorkaut password with this link:</p>
<p><a href="%s">%s</a></p>
<p>This link expires in %d minutes and can be used once.</p>
<p>If you did not ask to reset your password, you can safely ignore this email.</p>
<p>Vorkaut Team</p>
</body></html>`, link, link, minutes)
	return Message{
		Kind:    KindPasswordReset,
		Subject: "Reset your Vorkaut password",
		Text:    text,
		HTML:    html,
	}
}

func PurchaseReady(name, orderID, link string) Message {
	text := "Hello,\n\nYour Vorkaut training plan is ready.\n\nTraining plan: " + name + "\nOrder: " + orderID + "\n\nDownload: " + link + "\n\nOpen the Vorkaut app and verify this email address to unlock what this purchase includes.\n\nVorkaut Team\n"
	html := `<!DOCTYPE html><html><body style="font-family:sans-serif;line-height:1.5;color:#111">
<p>Hello,</p>
<p>Your Vorkaut training plan is ready.</p>
<p><strong>Training plan:</strong> ` + name + `<br><strong>Order:</strong> ` + orderID + `</p>
<p><a href="` + link + `">Download the training plan</a></p>
<p>Open the Vorkaut app and verify this email address to unlock what this purchase includes.</p>
<p>Vorkaut Team</p>
</body></html>`
	return Message{Kind: KindPurchase, Subject: "Your Vorkaut training plan is ready", Text: text, HTML: html}
}

func Manual(subject, text string) Message {
	escaped := html.EscapeString(text)
	escaped = strings.ReplaceAll(escaped, "\n", "<br>\n")
	page := `<!DOCTYPE html><html><body style="font-family:sans-serif;line-height:1.5;color:#111"><p>` +
		escaped + `</p><p>Vorkaut Team</p></body></html>`
	return Message{
		Kind:    KindManual,
		Subject: subject,
		Text:    text + "\n\nVorkaut Team\n",
		HTML:    page,
	}
}

func ContainsSecret(msg Message, secret string) bool {
	if secret == "" {
		return false
	}
	return strings.Contains(msg.Text, secret) || strings.Contains(msg.HTML, secret)
}
