package catalog

import (
	"regexp"
	"unicode/utf8"
)

const (
	// A page scrolls, so this is only the length after which the next smaller
	// heading starts a new one. About two phone screens.
	planPageWeight = 1600

	// A shorter part shares its page with the next one, and a shorter rest
	// stays on the page before.
	planShortWeight = 600

	// What takes space besides letters, in letters.
	tableRowWeight = 60
	figureWeight   = 500

	chapterPartLevel  = 3 // 3.1
	smallerPartLevel  = 4 // 3.1.1
	minorHeadingLevel = 5 // no number
)

var (
	numberedHeadingRe = regexp.MustCompile(`(?is)<h3[^>]*>\s*(?:\d+|[A-Z])\.\d+\s`)
	chapterPartRe     = regexp.MustCompile(`^(?:\d+|[A-Z])\.\d+\s`)
	smallerPartRe     = regexp.MustCompile(`^(?:\d+|[A-Z])(?:\.\d+){2,}\s`)
	typedNumberRe     = regexp.MustCompile(`^\d+\.\s*$`)
)

// pagesByHeading starts a page at every part of a chapter (3.1). A long part
// continues on another page from its next smaller heading.
func pagesByHeading(blocks []PlanBlock) []PlanPage {
	var pages []PlanPage
	var page []PlanBlock
	weight := 0
	hasPart := false
	isRest := false
	flush := func() {
		if last := len(pages) - 1; isRest && last >= 0 && weight < planShortWeight {
			pages[last].Blocks = append(pages[last].Blocks, page...)
		} else if len(page) > 0 {
			pages = append(pages, PlanPage{Blocks: page})
		}
		page, weight = nil, 0
	}
	for _, block := range blocks {
		if block.Type == "heading" && block.Level >= chapterPartLevel {
			block.Level = numberedLevel(block)
			startsPart := block.Level == chapterPartLevel
			// The opening text of a chapter stays with its first part.
			if (startsPart && hasPart && (isRest || weight >= planShortWeight)) ||
				(!startsPart && weight > planPageWeight) {
				flush()
				isRest = !startsPart
			}
			hasPart = hasPart || startsPart
		}
		page = append(page, block)
		weight += blockWeight(block)
	}
	flush()
	return pages
}

func numberedLevel(heading PlanBlock) int {
	switch {
	case smallerPartRe.MatchString(heading.Text):
		return smallerPartLevel
	case chapterPartRe.MatchString(heading.Text):
		return chapterPartLevel
	default:
		return minorHeadingLevel
	}
}

func blockWeight(block PlanBlock) int {
	weight := utf8.RuneCountInString(block.Text) +
		len(block.Rows)*tableRowWeight
	if len(block.Images) > 0 {
		weight += figureWeight
	}
	for _, part := range block.Parts {
		weight += utf8.RuneCountInString(part.Text)
	}
	return weight
}
