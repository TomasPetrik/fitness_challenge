package admin

import (
	"embed"
	"html/template"
)

//go:embed templates/*.html
var templatesFS embed.FS

func LoadTemplates() (*template.Template, error) {
	funcs := template.FuncMap{
		"formatMinorEUR": formatMinor,
	}
	return template.New("").Funcs(funcs).ParseFS(templatesFS, "templates/*.html")
}
