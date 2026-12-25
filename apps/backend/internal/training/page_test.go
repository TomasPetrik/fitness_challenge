package training

import (
	"strings"
	"testing"
	"time"
)

func TestAccountTrainingsExcludesKeptIDs(t *testing.T) {
	query := accountTrainings(2)
	if !strings.Contains(query, "client_id NOT IN (?,?)") {
		t.Fatalf("query = %s", query)
	}
	if accountTrainings(0) != `user_id = ?` {
		t.Fatalf("restore query = %s", accountTrainings(0))
	}
}

func TestCursorRoundTrip(t *testing.T) {
	started := time.Date(2026, 11, 30, 14, 5, 6, 123456000, time.UTC)
	encoded := EncodeCursor(started, "training-1")
	cursor, err := DecodeCursor(encoded)
	if err != nil {
		t.Fatal(err)
	}
	if !cursor.Valid || cursor.ClientID != "training-1" || !cursor.StartedAt.Equal(started) {
		t.Fatalf("cursor = %+v", cursor)
	}
}

func TestDecodeCursorRejectsGarbage(t *testing.T) {
	if _, err := DecodeCursor("not-a-cursor"); err == nil {
		t.Fatal("expected an invalid cursor")
	}
	if _, err := DecodeCursor(""); err != nil {
		t.Fatal("an empty cursor is the first page")
	}
}

func TestParseLimit(t *testing.T) {
	whole, err := parseLimit("")
	if err != nil || whole != 0 {
		t.Fatalf("empty limit = %d %v", whole, err)
	}
	page, err := parseLimit("20")
	if err != nil || page != 20 {
		t.Fatalf("limit 20 = %d %v", page, err)
	}
	capped, err := parseLimit("500")
	if err != nil || capped != maxPage {
		t.Fatalf("limit cap = %d %v", capped, err)
	}
	if _, err := parseLimit("0"); err == nil {
		t.Fatal("zero is not a page size")
	}
	if _, err := parseLimit("nope"); err == nil {
		t.Fatal("expected a bad limit")
	}
}

func TestListQueryPagesTheAccount(t *testing.T) {
	started := time.Date(2026, 11, 30, 12, 0, 0, 0, time.UTC)
	query, args := listQuery("user-1", PageCursor{
		StartedAt: started,
		ClientID:  "id-9",
		Valid:     true,
	}, 20)
	if !strings.Contains(query, "user_id = ?") || !strings.Contains(query, "LIMIT ?") {
		t.Fatalf("query = %s", query)
	}
	if strings.Contains(query, "device_id") || strings.Contains(query, "account_id") {
		t.Fatalf("history must stay on the user: %s", query)
	}
	if !strings.Contains(query, "superseded_at IS NULL") {
		t.Fatalf("query = %s", query)
	}
	if !strings.Contains(query, "deleted_at IS NULL") {
		t.Fatalf("query = %s", query)
	}
	if len(args) != 5 {
		t.Fatalf("args = %#v", args)
	}
	if args[0] != "user-1" || args[3] != "id-9" || args[4] != 21 {
		t.Fatalf("args = %#v", args)
	}
}

func TestListQueryWithoutUserReturnsNothing(t *testing.T) {
	query, args := listQuery("", PageCursor{}, 0)
	if !strings.Contains(query, "1 = 0") || strings.Contains(query, "device_id") {
		t.Fatalf("query = %s", query)
	}
	if len(args) != 0 {
		t.Fatalf("args = %#v", args)
	}
}
