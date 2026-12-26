package mail

import (
	"fmt"
	"net/url"
	"strings"
)

const (
	KindVerification  = "verification_code"
	KindPasswordReset = "password_reset"
	KindPurchase      = "purchase_ready"
	KindManual        = "manual"
)

// KindPasswordReset remains so older outbound emails still label as a password reset.

func VerificationCode(code string, minutes int) Message {
	return VerificationCodeWithLink(code, minutes, "")
}

// VerificationCodeWithLink adds a button that opens the app at openURL and hands
// it the code. The code travels in the URL fragment, which browsers never send
// to the server.
func VerificationCodeWithLink(code string, minutes int, openURL string) Message {
	if minutes < 1 {
		minutes = 5
	}
	link, linkText := "", ""
	if openURL != "" {
		link = openURL + "#code=" + url.QueryEscape(code)
		linkText = "\nSign in with one tap on this phone:\n" + link + "\n"
	}
	text := fmt.Sprintf(`Hello,

Your PETRIK FITNESS CHALLENGE verification code is:

%s
%s
This code expires in %d minutes.

If you did not request this code, you can safely ignore this email.

PETRIK FITNESS CHALLENGE
`, code, linkText, minutes)
	return Message{
		Kind: KindVerification,
		// The code comes first so a collapsed notification still shows it.
		Subject:        code + " is your PETRIK FITNESS CHALLENGE code",
		Text:           text,
		HTML:           verificationHTML(code, minutes, link),
		ArchiveSubject: "Your PETRIK FITNESS CHALLENGE verification code",
		ArchiveHTML:    verificationHTML("••••••", minutes, openURL),
	}
}

func verificationHTML(code string, minutes int, link string) string {
	rows := letterCode(code)
	if link != "" {
		rows += letterButton(link, "Sign in to the app")
	}
	return letterHTML(
		"Your verification code",
		fmt.Sprintf("Your PETRIK FITNESS CHALLENGE code is %s. It expires in %d minutes.", code, minutes),
		fmt.Sprintf("Enter this code in the PETRIK FITNESS CHALLENGE app. It expires in %d minutes.", minutes),
		rows,
		"If you did not request this code, you can ignore this email.",
	)
}

// PurchaseReady confirms a purchase. programURL is the buyer's personal link to
// the program, empty when the product has none.
func PurchaseReady(name, orderID, link, programURL string) Message {
	play := "https://play.google.com/store/apps/details?id=com.petrixon.fch"
	read, buttons := "", letterButton(link, "Open the app")
	lead := "Sign in with this email address to unlock the training program and the premium account."
	if programURL != "" {
		read = "Read the program in your browser: " + programURL + "\nThis link is personal and the program carries your name.\n\n"
		buttons = letterButton(programURL, "Read the program") + buttons
		lead = "Read the program in your browser. Sign in to the app with this email address to create your personalized plan and use the premium account. The link is personal and the program carries your name."
	}
	text := "Hello,\n\nYour PETRIK FITNESS CHALLENGE purchase is ready.\n\nTraining program: " + name + "\nOrder: " + orderID + "\n\n" + read + "This purchase includes the training program and a premium account in the app. Sign in with this email address.\n\nContinue: " + link + "\nGoogle Play: " + play + "\n\nThe iPhone app is not in the App Store yet.\n\nPETRIK FITNESS CHALLENGE\n"
	page := letterHTML(
		"Your training program is ready",
		"Your training program and premium account are ready.",
		lead,
		letterFacts([][2]string{{"Training program", name}, {"Order", orderID}})+buttons,
		"On Android the button opens the app or Google Play. The iPhone app is not available yet. "+play,
	)
	return Message{Kind: KindPurchase, Subject: "Your PETRIK FITNESS CHALLENGE training program is ready", Text: text, HTML: page}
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
