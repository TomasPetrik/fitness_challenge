package catalog

import (
	"strconv"
	"strings"

	"golang.org/x/net/html"
)

// planSiteURL completes the picture addresses, which are relative on the web.
const planSiteURL = "https://fitness.petrixon.com/"

// inlineParts turns the text of a paragraph or a list line into runs with one
// style each. Spaces collapse the way a browser shows them.
func inlineParts(n *html.Node, wholeParagraphChange bool) []PlanInlinePart {
	var parts []PlanInlinePart
	add := func(kind, text string) {
		if last := len(parts) - 1; last >= 0 {
			if endsWithSpace(parts[last].Text) {
				text = strings.TrimPrefix(text, " ")
			}
			if text != "" && parts[last].Type == kind && len(parts[last].Links) == 0 {
				parts[last].Text += text
				return
			}
		} else {
			text = strings.TrimLeft(text, " ")
		}
		if text != "" {
			parts = append(parts, PlanInlinePart{Type: kind, Text: text})
		}
	}
	var walk func(node *html.Node, kind string)
	walk = func(node *html.Node, kind string) {
		if node.Type == html.TextNode {
			add(kind, collapseSpaces(node.Data))
			return
		}
		if node.Type != html.ElementNode || isHiddenInPlan(node) {
			return
		}
		switch {
		case node.Data == "br":
			if last := len(parts) - 1; last >= 0 {
				parts[last].Text = strings.TrimRight(parts[last].Text, " ")
				add(kind, "\n")
			}
			return
		case hasClass(node, "app-chip"):
			parts = append(parts, PlanInlinePart{Type: "chip", Text: textContent(node)})
			return
		case hasClass(node, "source"):
			if links := webLinks(node); len(links) > 0 {
				parts = append(parts, PlanInlinePart{Type: "source", Text: "zdroj", Links: links})
			}
			return
		case node.Data == "a":
			if links := webLinks(node); len(links) > 0 {
				parts = append(parts, PlanInlinePart{Type: "link", Text: links[0].Text, Links: links})
				return
			}
		case hasClass(node, "ai-change"):
			kind = "change"
		case (node.Data == "strong" || node.Data == "b") && kind == "text":
			kind = "strong"
		}
		for c := node.FirstChild; c != nil; c = c.NextSibling {
			walk(c, kind)
		}
	}
	kind := "text"
	if wholeParagraphChange {
		kind = "change"
	}
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		walk(c, kind)
	}
	for len(parts) > 0 {
		last := &parts[len(parts)-1]
		last.Text = strings.TrimRight(last.Text, " \n")
		if last.Text != "" {
			break
		}
		parts = parts[:len(parts)-1]
	}
	return parts
}

// webLinks lists the links in the node, or the node itself, that leave the
// document. A link to another chapter has no target in the app.
func webLinks(n *html.Node) []PlanLink {
	var links []PlanLink
	var walk func(*html.Node)
	walk = func(node *html.Node) {
		if node.Type == html.ElementNode && node.Data == "a" {
			url := attr(node, "href")
			if strings.HasPrefix(url, "https://") || strings.HasPrefix(url, "http://") {
				links = append(links, PlanLink{Text: textContent(node), URL: url})
			}
			return
		}
		for c := node.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(n)
	return links
}

// listBlocks keeps the lines of a list together. Tables or lists nested in a
// line follow after it.
func listBlocks(n *html.Node) []PlanBlock {
	block := PlanBlock{Type: "list"}
	var lines []string
	number := 0
	for li := n.FirstChild; li != nil; li = li.NextSibling {
		if li.Type != html.ElementNode || li.Data != "li" {
			continue
		}
		parts := inlineParts(li, hasClass(li, "ai-change"))
		if len(parts) == 0 {
			continue
		}
		number++
		marker := "•"
		if n.Data == "ol" {
			marker = strconv.Itoa(number) + "."
			// Some lists on the web write their number as bold text.
			if parts[0].Type == "strong" && len(parts) > 1 && typedNumberRe.MatchString(parts[0].Text) {
				marker = strings.TrimSpace(parts[0].Text)
				parts = parts[1:]
				parts[0].Text = strings.TrimLeft(parts[0].Text, " ")
			}
		}
		block.Entries = append(block.Entries, PlanListEntry{Marker: marker, Parts: parts})
		lines = append(lines, marker+" "+plainText(parts))
	}
	if len(block.Entries) == 0 {
		return nil
	}
	// Installed versions that do not know lists show the text of the block.
	block.Text = strings.Join(lines, "\n")
	return []PlanBlock{block}
}

// figureBlocks shows the pictures of a figure in one row with its caption.
func figureBlocks(n *html.Node) []PlanBlock {
	block := PlanBlock{Type: "figure"}
	var walk func(*html.Node)
	walk = func(node *html.Node) {
		if node.Type == html.ElementNode {
			switch node.Data {
			case "img":
				src := attr(node, "src")
				if src == "" || strings.HasPrefix(src, "data:") {
					return
				}
				if !strings.Contains(src, "://") {
					src = planSiteURL + strings.TrimLeft(src, "/")
				}
				block.Images = append(block.Images, PlanImage{URL: src, Alt: attr(node, "alt")})
				return
			case "figcaption":
				block.Text = textContent(node)
				return
			}
		}
		for c := node.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(n)
	if len(block.Images) == 0 {
		return nil
	}
	return []PlanBlock{block}
}

// isPlanCard tells a small framed text from an article that only groups a part
// of a chapter. A card holds plain lines, so it must not contain more.
func isPlanCard(n *html.Node) bool {
	found := false
	var walk func(*html.Node)
	walk = func(node *html.Node) {
		for c := node.FirstChild; c != nil; c = c.NextSibling {
			if c.Type == html.ElementNode {
				switch c.Data {
				case "table", "ul", "ol", "figure", "details":
					found = true
				}
				walk(c)
			}
		}
	}
	walk(n)
	return !found && attr(n, "id") == ""
}

func isHiddenInPlan(n *html.Node) bool {
	switch n.Data {
	case "button", "input", "select", "script", "style":
		return true
	}
	if hasClass(n, "material-symbols-outlined") {
		return true
	}
	for _, a := range n.Attr {
		if a.Key == "hidden" {
			return true
		}
	}
	return false
}

func attr(n *html.Node, key string) string {
	for _, a := range n.Attr {
		if a.Key == key {
			return strings.TrimSpace(a.Val)
		}
	}
	return ""
}

// collapseSpaces keeps one space where the source has any, also at the ends.
// A no-break space stays.
func collapseSpaces(s string) string {
	var b strings.Builder
	space := false
	for _, r := range s {
		switch r {
		case ' ', '\n', '\t', '\r':
			space = true
			continue
		}
		if space {
			b.WriteByte(' ')
			space = false
		}
		b.WriteRune(r)
	}
	if space {
		b.WriteByte(' ')
	}
	return b.String()
}

func endsWithSpace(s string) bool {
	return strings.HasSuffix(s, " ") || strings.HasSuffix(s, "\n")
}

// plainText joins the parts without their source labels.
func plainText(parts []PlanInlinePart) string {
	var b strings.Builder
	for _, part := range parts {
		if part.Type != "source" {
			b.WriteString(part.Text)
		}
	}
	return strings.TrimSpace(b.String())
}
