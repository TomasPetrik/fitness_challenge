package catalog

import (
	"encoding/base64"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

const planBundledAttr = `data-plan-bundled="1"`

var (
	stylesheetLink = regexp.MustCompile(`(?i)<link\s+[^>]*rel=["']stylesheet["'][^>]*href=["']/styles\.css[^"']*["'][^>]*>\s*`)
	logoSrc        = regexp.MustCompile(`src="/logo-v1\.png"`)
	htmlOpen       = regexp.MustCompile(`(?i)<html(\s[^>]*)?>`)
)

// BundlePlanHTML inlines site CSS and the logo so the plan works as one HTML document
// (admin preview, app WebView, published file) without separate /styles.css.
func BundlePlanHTML(html, webRoot string) (string, error) {
	html = strings.TrimSpace(html)
	if html == "" {
		return "", nil
	}
	if strings.Contains(html, planBundledAttr) && !stylesheetLink.MatchString(html) {
		return html, nil
	}
	css, err := readWebAsset(webRoot, "styles.css")
	if err != nil {
		return "", fmt.Errorf("plan bundle styles: %w", err)
	}
	logo, err := readWebAsset(webRoot, "logo-v1.png")
	if err != nil {
		return "", fmt.Errorf("plan bundle logo: %w", err)
	}
	logoData := "data:image/png;base64," + base64.StdEncoding.EncodeToString(logo)

	out := stylesheetLink.ReplaceAllString(html, "")
	out = logoSrc.ReplaceAllString(out, `src="`+logoData+`"`)

	inject := "<style>\n" + string(css) + "\n</style>\n"
	if htmlOpen.MatchString(out) {
		out = htmlOpen.ReplaceAllStringFunc(out, func(tag string) string {
			if strings.Contains(tag, planBundledAttr) {
				return tag
			}
			if strings.HasSuffix(tag, ">") && tag != "<html>" {
				return strings.TrimSuffix(tag, ">") + " " + planBundledAttr + ">"
			}
			return `<html ` + planBundledAttr + `>`
		})
	} else {
		out = `<html ` + planBundledAttr + `>` + out
	}
	headClose := regexp.MustCompile(`(?i)</head>`)
	if headClose.MatchString(out) {
		out = headClose.ReplaceAllString(out, inject+"</head>")
	} else {
		out = strings.Replace(out, ">", ">"+inject, 1)
	}
	return out, nil
}

func readWebAsset(webRoot, name string) ([]byte, error) {
	if webRoot == "" {
		return nil, os.ErrNotExist
	}
	return os.ReadFile(filepath.Join(webRoot, name))
}

func (s *Service) preparePlanHTML(html string) (string, error) {
	return BundlePlanHTML(html, s.WebRoot)
}

// RenderPlanHTML bundles legacy plan HTML when needed (same as on save).
func (s *Service) RenderPlanHTML(html string) (string, error) {
	return s.preparePlanHTML(html)
}