package mail

import (
	"fmt"
	"strings"
)

const (
	KindVerification  = "verification_code"
	KindPasswordReset = "password_reset"
	KindPurchase      = "purchase_ready"
	KindManual        = "manual"
)

func VerificationCode(code string, minutes int) Message {
	if minutes < 1 {
		minutes = 5
	}
	text := fmt.Sprintf(`Hello,

Your Vorkaut verification code is:

%s

This code expires in %d minutes.

If you did not request this code, you can safely ignore this email.

Vorkaut Team
`, code, minutes)
	return Message{
		Kind:        KindVerification,
		Subject:     "Your Vorkaut verification code",
		Text:        text,
		HTML:        verificationHTML(code, minutes),
		ArchiveHTML: verificationHTML("••••••", minutes),
	}
}

func verificationHTML(code string, minutes int) string {
	return letterHTML(
		"Your verification code",
		fmt.Sprintf("Your Vorkaut code is %s. It expires in %d minutes.", code, minutes),
		fmt.Sprintf("Enter this code in the Vorkaut app. It expires in %d minutes.", minutes),
		letterCode(code),
		"If you did not request this code, you can ignore this email.",
	)
}

func PasswordReset(link string, minutes int) Message {
	text := fmt.Sprintf(`Hello,

Reset your Vorkaut password with this link:

%s

This link expires in %d minutes and can be used once.

If you did not ask to reset your password, you can safely ignore this email.

Vorkaut Team
`, link, minutes)
	return Message{
		Kind:        KindPasswordReset,
		Subject:     "Reset your Vorkaut password",
		Text:        text,
		HTML:        passwordResetHTML(link, minutes),
		ArchiveHTML: passwordResetHTML("https://vorkaut.com/reset-password", minutes),
	}
}

func passwordResetHTML(link string, minutes int) string {
	return letterHTML(
		"Reset your password",
		fmt.Sprintf("Reset your Vorkaut password. This link expires in %d minutes.", minutes),
		fmt.Sprintf("This link expires in %d minutes and can be used once.", minutes),
		letterButton(link, "Reset password"),
		"If you did not ask to reset your password, you can ignore this email.",
	)
}

func PurchaseReady(name, orderID, link string) Message {
	text := "Hello,\n\nYour Vorkaut training plan is ready.\n\nTraining plan: " + name + "\nOrder: " + orderID + "\n\nDownload: " + link + "\n\nOpen the Vorkaut app and verify this email address to unlock what this purchase includes.\n\nVorkaut Team\n"
	page := letterHTML(
		"Your training plan is ready",
		"Your Vorkaut training plan is ready.",
		"Download it with the button below.",
		letterFacts([][2]string{{"Training plan", name}, {"Order", orderID}})+letterButton(link, "Download the training plan"),
		"Open the Vorkaut app and verify this email address to unlock what this purchase includes.",
	)
	return Message{Kind: KindPurchase, Subject: "Your Vorkaut training plan is ready", Text: text, HTML: page}
}

func Manual(subject, text string) Message {
	page := letterHTML(subject, subject, "", letterProse(text), "")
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
