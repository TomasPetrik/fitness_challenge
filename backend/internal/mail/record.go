package mail

import (
	"context"
	"strings"
	"unicode/utf8"
)

type Delivery struct {
	Recipient string
	Subject   string
	Kind      string
	Status    string
	Error     string
	Provider  string
	Body      string
}

type Recorder interface {
	RecordEmail(ctx context.Context, delivery Delivery) error
}

// RecordingSender writes one row for every attempt. Verification codes and
// password-reset links stay out of that row.
type RecordingSender struct {
	Next     Sender
	Record   Recorder
	Provider string
}

func (s RecordingSender) Send(ctx context.Context, msg Message) error {
	err := s.Next.Send(ctx, msg)
	if s.Record == nil {
		return err
	}
	delivery := Delivery{
		Recipient: clip(msg.To, 255),
		Subject:   clip(msg.Subject, 255),
		Kind:      clip(kindOr(msg.Kind), 32),
		Provider:  clip(s.Provider, 16),
		Status:    "sent",
	}
	if err != nil {
		delivery.Status = "failed"
		delivery.Error = clip(err.Error(), 500)
	}
	if storesBody(msg.Kind) {
		delivery.Body = clip(msg.Text, 8000)
	}
	_ = s.Record.RecordEmail(context.WithoutCancel(ctx), delivery)
	return err
}

func kindOr(kind string) string {
	if strings.TrimSpace(kind) == "" {
		return "unknown"
	}
	return kind
}

func storesBody(kind string) bool {
	return kind == KindManual
}

func clip(value string, max int) string {
	value = strings.TrimSpace(value)
	if max <= 0 || utf8.RuneCountInString(value) <= max {
		return value
	}
	count := 0
	for i := range value {
		if count == max {
			return value[:i]
		}
		count++
	}
	return value
}
