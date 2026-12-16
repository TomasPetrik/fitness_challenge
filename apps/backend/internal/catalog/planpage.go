package catalog

import (
	"errors"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

// Bundled plans inline CSS and a base64 logo; legacy marketing HTML can exceed 2 MiB.
const maxPlanHTML = 8 << 20

var planSlugPattern = regexp.MustCompile(`^[a-z0-9](?:[a-z0-9-]{0,78}[a-z0-9])?$`)

var (
	ErrPlanSlug     = errors.New("plan slug")
	ErrPlanHTMLSize = errors.New("plan html")
)

// NormalizePlanSlug trims input and strips a trailing ".html".
func NormalizePlanSlug(raw string) (string, error) {
	raw = strings.TrimSpace(strings.ToLower(raw))
	raw = strings.TrimSuffix(raw, ".html")
	if raw == "" {
		return "", nil
	}
	if !planSlugPattern.MatchString(raw) {
		return "", ErrPlanSlug
	}
	return raw, nil
}

func validatePlanHTML(html string) error {
	if len(html) > maxPlanHTML {
		return ErrPlanHTMLSize
	}
	return nil
}

func ValidatePlanHTMLForForm(html string) error {
	return validatePlanHTML(html)
}

func (s *Service) syncPlanToWeb(slug, html string) error {
	if s.WebRoot == "" || slug == "" || strings.TrimSpace(html) == "" {
		return nil
	}
	dest := filepath.Join(s.WebRoot, slug+".html")
	tmp := dest + ".tmp"
	if err := os.MkdirAll(filepath.Dir(dest), 0o750); err != nil {
		return err
	}
	if err := os.WriteFile(tmp, []byte(html), 0o644); err != nil {
		return err
	}
	if err := os.Chmod(tmp, 0o644); err != nil {
		_ = os.Remove(tmp)
		return err
	}
	return os.Rename(tmp, dest)
}