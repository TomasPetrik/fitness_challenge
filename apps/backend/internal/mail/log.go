package mail

import (
	"context"
	"log/slog"
)

// LogSender records that a message was handed off. It never writes the body,
// so a verification code or reset token cannot land in the log.
type LogSender struct {
	Log       *slog.Logger
	FromName  string
	FromEmail string
}

func (s LogSender) Send(ctx context.Context, msg Message) error {
	log := s.Log
	if log == nil {
		log = slog.Default()
	}
	log.InfoContext(ctx, "email queued",
		"to", msg.To,
		"subject", storedSubject(msg),
		"from", s.FromEmail,
	)
	return nil
}
