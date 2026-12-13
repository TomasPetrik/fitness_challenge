package entitlement

import "time"

type Program struct {
	ProductID string `json:"product_id"`
	Name      string `json:"name"`
	Status    string `json:"status"`
	PlanSlug  string `json:"plan_slug,omitempty"`
}

type Summary struct {
	Premium           bool       `json:"premium"`
	PremiumValidUntil *time.Time `json:"premium_valid_until"`
	PurchasedPrograms []Program  `json:"purchased_programs"`
}

type Row struct {
	Type             string
	Status           string
	Until            *time.Time
	ProductID        string
	Name             string
	PlanSlug         string
	IncludesPremium  bool
}

func Summarize(rows []Row, now time.Time) Summary {
	out := Summary{PurchasedPrograms: []Program{}}
	var until *time.Time
	openEnded := false
	for _, row := range rows {
		if !grants(row, now) {
			continue
		}
		switch row.Type {
		case "purchased_program":
			if row.ProductID == "" {
				continue
			}
			out.PurchasedPrograms = append(out.PurchasedPrograms, Program{
				ProductID: row.ProductID,
				Name:      row.Name,
				Status:    "active",
				PlanSlug:  row.PlanSlug,
			})
			if row.IncludesPremium {
				out.Premium = true
				openEnded = true
			}
		case "premium", "subscription":
			out.Premium = true
			if row.Until == nil {
				openEnded = true
				continue
			}
			if until == nil || row.Until.After(*until) {
				next := *row.Until
				until = &next
			}
		}
	}
	if out.Premium && !openEnded {
		out.PremiumValidUntil = until
	}
	return out
}

func grants(row Row, now time.Time) bool {
	if row.Status != "active" {
		return false
	}
	if row.Until != nil && !row.Until.After(now) {
		return false
	}
	return true
}
