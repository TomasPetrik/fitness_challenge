package mail

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
)

type ResendSender struct {
	APIKey    string
	FromName  string
	FromEmail string
	Client    *http.Client
}

func (s ResendSender) Send(ctx context.Context, msg Message) error {
	if strings.TrimSpace(s.APIKey) == "" {
		return fmt.Errorf("resend api key is empty")
	}
	body := map[string]any{
		"from":    fmt.Sprintf("%s <%s>", s.FromName, s.FromEmail),
		"to":      []string{msg.To},
		"subject": msg.Subject,
		"text":    msg.Text,
		"html":    msg.HTML,
	}
	if msg.ReplyTo != "" {
		body["reply_to"] = msg.ReplyTo
	}
	raw, err := json.Marshal(body)
	if err != nil {
		return err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, "https://api.resend.com/emails", bytes.NewReader(raw))
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "Bearer "+s.APIKey)
	req.Header.Set("Content-Type", "application/json")
	client := s.Client
	if client == nil {
		client = &http.Client{Timeout: 10 * time.Second}
	}
	resp, err := client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		snippet, _ := io.ReadAll(io.LimitReader(resp.Body, 300))
		detail := strings.TrimSpace(string(snippet))
		if detail == "" {
			return fmt.Errorf("resend status %d", resp.StatusCode)
		}
		return fmt.Errorf("resend status %d: %s", resp.StatusCode, detail)
	}
	return nil
}
