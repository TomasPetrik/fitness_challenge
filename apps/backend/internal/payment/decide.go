package payment

// Outcome is what a verified GoPay payment is allowed to do.
type Outcome int

const (
	OutcomePending Outcome = iota
	OutcomeGrant
	OutcomeCancel
	OutcomeRevoke
	OutcomeReject
)

func Decide(state string, amount int, currency string, expectAmount int, expectCurrency string) Outcome {
	switch state {
	case "PAID":
		if amount != expectAmount || currency != expectCurrency {
			return OutcomeReject
		}
		return OutcomeGrant
	case "CANCELED", "TIMEOUTED":
		return OutcomeCancel
	case "REFUNDED", "PARTIALLY_REFUNDED":
		return OutcomeRevoke
	default:
		return OutcomePending
	}
}

func OrderStatus(outcome Outcome, state string) string {
	switch outcome {
	case OutcomeGrant:
		return "paid"
	case OutcomeCancel:
		if state == "TIMEOUTED" {
			return "timeout"
		}
		return "canceled"
	case OutcomeRevoke:
		if state == "PARTIALLY_REFUNDED" {
			return "partially_refunded"
		}
		return "refunded"
	default:
		return "pending"
	}
}
