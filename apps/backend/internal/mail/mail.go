package mail

import "context"

type Message struct {
	To          string
	Subject     string
	Text        string
	HTML        string
	ArchiveHTML string
	ReplyTo     string
	Kind        string
}

// PreviewCode is a sample shown in the console. It is never a live code.
const PreviewCode = "482916"

type Sender interface {
	Send(ctx context.Context, msg Message) error
}
