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

Your PETRIK FITNESS CHALLENGE verification code is:

%s

This code expires in %d minutes.

If you did not request this code, you can safely ignore this email.

PETRIK FITNESS CHALLENGE
`, code, minutes)
	return Message{
		Kind:        KindVerification,
		Subject:     "Your PETRIK FITNESS CHALLENGE verification code",
		Text:        text,
		HTML:        verificationHTML(code, minutes),
		ArchiveHTML: verificationHTML("••••••", minutes),
	}
}

func verificationHTML(code string, minutes int) string {
	return letterHTML(
		"Your verification code",
		fmt.Sprintf("Your PETRIK FITNESS CHALLENGE code is %s. It expires in %d minutes.", code, minutes),
		fmt.Sprintf("Enter this code in the PETRIK FITNESS CHALLENGE app. It expires in %d minutes.", minutes),
		letterCode(code),
		"If you did not request this code, you can ignore this email.",
	)
}

func PasswordReset(link string, minutes int) Message {
	text := fmt.Sprintf(`Hello,

Reset your PETRIK FITNESS CHALLENGE password with this link:

%s

This link expires in %d minutes and can be used once.

If you did not ask to reset your password, you can safely ignore this email.

PETRIK FITNESS CHALLENGE
`, link, minutes)
	return Message{
		Kind:        KindPasswordReset,
		Subject:     "Reset your PETRIK FITNESS CHALLENGE password",
		Text:        text,
		HTML:        passwordResetHTML(link, minutes),
		ArchiveHTML: passwordResetHTML("https://fitness.petrixon.com/reset-password", minutes),
	}
}

func passwordResetHTML(link string, minutes int) string {
	return letterHTML(
		"Reset your password",
		fmt.Sprintf("Reset your password. This link expires in %d minutes.", minutes),
		fmt.Sprintf("This link expires in %d minutes and can be used once.", minutes),
		letterButton(link, "Reset password"),
		"If you did not ask to reset your password, you can ignore this email.",
	)
}

func PurchaseReady(name, orderID, link string) Message {
	play := "https://play.google.com/store/apps/details?id=com.petrixon.fch"
	text := "Hello,\n\nYour PETRIK FITNESS CHALLENGE purchase is ready.\n\nTraining plan: " + name + "\nOrder: " + orderID + "\n\nThis purchase includes the training plan and a premium account in the app. Sign in with this email address.\n\nContinue: " + link + "\nGoogle Play: " + play + "\n\nThe iPhone app is not in the App Store yet.\n\nPETRIK FITNESS CHALLENGE\n"
	page := letterHTML(
		"Your training plan is ready",
		"Your training plan and premium account are in the app.",
		"Sign in with this email address to unlock the training plan and the premium account.",
		letterFacts([][2]string{{"Training plan", name}, {"Order", orderID}})+letterButton(link, "Open the app"),
		"On Android the button opens the app or Google Play. The iPhone app is not available yet. "+play,
	)
	return Message{Kind: KindPurchase, Subject: "Your PETRIK FITNESS CHALLENGE training plan is ready", Text: text, HTML: page}
}

func Manual(subject, text string) Message {
	page := letterHTML(subject, subject, "", letterProse(text), "")
	return Message{
		Kind:    KindManual,
		Subject: subject,
		Text:    text + "\n\nPETRIK FITNESS CHALLENGE\n",
		HTML:    page,
	}
}

func ContainsSecret(msg Message, secret string) bool {
	if secret == "" {
		return false
	}
	return strings.Contains(msg.Text, secret) || strings.Contains(msg.HTML, secret)
}
