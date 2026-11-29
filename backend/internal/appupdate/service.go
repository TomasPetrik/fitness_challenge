package appupdate

import (
	"context"
	"database/sql"
	"sync"
)

type Policy struct {
	Platform          string
	MinSupportedBuild int
	LatestBuild       int
	UpdateURL         string
	Message           string
}

type UpdateResponse struct {
	Status            string `json:"status"`
	MinSupportedBuild int    `json:"min_supported_build"`
	LatestBuild       int    `json:"latest_build"`
	UpdateURL         string `json:"update_url,omitempty"`
	Message           string `json:"message,omitempty"`
}

type Service struct {
	DB *sql.DB

	mu    sync.RWMutex
	cache map[string]Policy
}

func New(sqlDB *sql.DB) *Service {
	svc := &Service{DB: sqlDB, cache: map[string]Policy{}}
	_ = svc.Reload(context.Background())
	return svc
}

func (s *Service) Reload(ctx context.Context) error {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT platform, min_supported_build, latest_build,
			COALESCE(update_url, ''), COALESCE(message, '')
		FROM app_update_policies`)
	if err != nil {
		return err
	}
	defer rows.Close()
	next := map[string]Policy{}
	for rows.Next() {
		var policy Policy
		if err := rows.Scan(&policy.Platform, &policy.MinSupportedBuild, &policy.LatestBuild, &policy.UpdateURL, &policy.Message); err != nil {
			return err
		}
		next[policy.Platform] = policy
	}
	if err := rows.Err(); err != nil {
		return err
	}
	s.mu.Lock()
	s.cache = next
	s.mu.Unlock()
	return nil
}

func (s *Service) Policy(platform string) Policy {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cache[platform]
}

func Evaluate(policy Policy, build int) UpdateResponse {
	out := UpdateResponse{
		MinSupportedBuild: policy.MinSupportedBuild,
		LatestBuild:       policy.LatestBuild,
		UpdateURL:         policy.UpdateURL,
		Message:           policy.Message,
		Status:            "none",
	}
	if policy.MinSupportedBuild > 0 && build < policy.MinSupportedBuild {
		out.Status = "required"
		if out.Message == "" {
			out.Message = "Please update Fitness Challenge to keep using the app."
		}
		return out
	}
	if policy.LatestBuild > 0 && build < policy.LatestBuild {
		out.Status = "recommended"
		if out.Message == "" {
			out.Message = "A newer version of Fitness Challenge is available."
		}
	}
	return out
}

func (s *Service) Evaluate(platform string, build int) UpdateResponse {
	return Evaluate(s.Policy(platform), build)
}

func (s *Service) Set(ctx context.Context, platform string, minBuild, latest int, url, message, adminID string) error {
	var updatedBy any
	if adminID != "" {
		updatedBy = adminID
	}
	_, err := s.DB.ExecContext(ctx, `
		UPDATE app_update_policies
		SET min_supported_build = ?, latest_build = ?, update_url = NULLIF(?, ''),
			message = NULLIF(?, ''), updated_by = ?
		WHERE platform = ?`, minBuild, latest, url, message, updatedBy, platform)
	if err != nil {
		return err
	}
	return s.Reload(ctx)
}

func (s *Service) CountBlocked(ctx context.Context, platform string, minBuild int) (int, error) {
	var count int
	err := s.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM devices
		WHERE platform = ? AND app_build IS NOT NULL AND app_build < ?`, platform, minBuild).Scan(&count)
	return count, err
}
