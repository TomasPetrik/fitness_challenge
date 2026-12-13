package catalog

import (
	"errors"
	"strings"
)

const (
	KindPlan         = "plan"
	KindUpgrade      = "upgrade"
	KindSubscription = "subscription"

	PeriodMonth = "month"
	PeriodYear  = "year"
)

var ErrProductKind = errors.New("invalid product kind")

func NormalizeKind(raw string) (string, error) {
	k := strings.TrimSpace(strings.ToLower(raw))
	if k == "" {
		return KindPlan, nil
	}
	switch k {
	case KindPlan, KindUpgrade, KindSubscription:
		return k, nil
	default:
		return "", ErrProductKind
	}
}

func NormalizeSubscriptionPeriod(raw string) (string, error) {
	p := strings.TrimSpace(strings.ToLower(raw))
	if p == "" {
		return "", nil
	}
	switch p {
	case PeriodMonth, PeriodYear:
		return p, nil
	default:
		return "", errors.New("invalid subscription period")
	}
}

func ValidateProductRules(kind, period, upgradeRequires string) error {
	switch kind {
	case KindPlan:
		if period != "" {
			return errors.New("subscription period only for subscriptions")
		}
		return nil
	case KindUpgrade:
		if period != "" {
			return errors.New("subscription period only for subscriptions")
		}
		if strings.TrimSpace(upgradeRequires) == "" {
			return errors.New("upgrade requires a base product")
		}
		return nil
	case KindSubscription:
		if period != PeriodMonth && period != PeriodYear {
			return errors.New("subscription period required")
		}
		if strings.TrimSpace(upgradeRequires) != "" {
			return errors.New("upgrade base only for upgrades")
		}
		return nil
	default:
		return ErrProductKind
	}
}

func WebCheckoutAllowed(kind string) bool {
	return kind == KindPlan || kind == KindUpgrade
}