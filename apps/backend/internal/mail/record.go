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

// RecordingSender writes one row for every attempt. The stored HTML keeps the
// layout. A verification code and a password-reset link are replaced before
// the row is written.
type RecordingSender struct {
	Next     Sender
	Record   Recorder
	Provider string
}

type ReturningID interface {
	SendReturningID(ctx context.Context, msg Message) (string, error)
}

func (s RecordingSender) SendReturningID(ctx context.Context, msg Message) (string, error) {
	if next, ok := s.Next.(ReturningID); ok {
		id, err := next.SendReturningID(ctx, msg)
		s.recordAttempt(ctx, msg, err)
		return id, err
	}
	err := s.Send(ctx, msg)
	return "", err
}

func (s RecordingSender) Send(ctx context.Context, msg Message) error {
	err := s.Next.Send(ctx, msg)
	s.recordAttempt(ctx, msg, err)
	return err
}

func (s RecordingSender) recordAttempt(ctx context.Context, msg Message, err error) {
	if s.Record == nil {
		return
	}
	delivery := Delivery{
		Recipient: clip(msg.To, 255),
		Subject:   clip(storedSubject(msg), 255),
		Kind:      clip(kindOr(msg.Kind), 32),
		Provider:  clip(s.Provider, 16),
		Status:    "sent",
	}
	if err != nil {
		delivery.Status = "failed"
		delivery.Error = clip(err.Error(), 500)
	}
	delivery.Body = clip(storedHTML(msg), 60000)
	_ = s.Record.RecordEmail(context.WithoutCancel(ctx), delivery)
}

func kindOr(kind string) string {
	if strings.TrimSpace(kind) == "" {
		return "unknown"
	}
	return kind
}

// storedSubject is the subject that may be stored or logged.
func storedSubject(msg Message) string {
	if msg.Kind == KindVerification || msg.Kind == KindPasswordReset || msg.ArchiveSubject != "" {
		return msg.ArchiveSubject
	}
	return msg.Subject
}

func storedHTML(msg Message) string {
	if msg.Kind == KindVerification || msg.Kind == KindPasswordReset {
		return msg.ArchiveHTML
	}
	if msg.ArchiveHTML != "" {
		return msg.ArchiveHTML
	}
	if msg.HTML != "" {
		return msg.HTML
	}
	return msg.Text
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
