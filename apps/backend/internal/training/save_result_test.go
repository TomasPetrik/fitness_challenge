package training

import (
	"database/sql"
	"testing"
	"time"
)

func TestStaleUpload(t *testing.T) {
	server := time.Date(2026, 12, 24, 13, 0, 0, 0, time.UTC)
	base := time.Date(2026, 12, 24, 12, 0, 0, 0, time.UTC)
	if !staleUpload(server, base, true) {
		t.Fatal("expected stale")
	}
	if staleUpload(base, server, true) {
		t.Fatal("expected fresh")
	}
	if staleUpload(server, base, false) {
		t.Fatal("missing base should not stale")
	}
}

func TestDegradesHeartRecord(t *testing.T) {
	max := sql.NullInt64{Int64: 140, Valid: true}
	if !degradesHeartRecord(max, []Sample{{BPM: 0}}) {
		t.Fatal("all zero should degrade")
	}
	if degradesHeartRecord(max, []Sample{{BPM: 120}}) {
		t.Fatal("good sample should not degrade")
	}
	if degradesHeartRecord(sql.NullInt64{}, []Sample{{BPM: 0}}) {
		t.Fatal("no prior max should not degrade")
	}
}
