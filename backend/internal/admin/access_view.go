package admin

import "fitness_challenge/backend/internal/accesspreview"

// accessView is what the console shows beside the override control.
// Real is the purchased entitlement. Forced is the mode the app is told to use.
type accessView struct {
	Real   string
	Forced string
}

func accessViewFrom(picture accesspreview.Picture) accessView {
	real := "Free"
	if picture.Entitled {
		real = "Premium"
	}
	if !picture.Forced {
		return accessView{Real: real, Forced: "Not forced"}
	}
	word := "Free"
	if picture.Mode == accesspreview.Premium {
		word = "Premium"
	}
	where := "global"
	switch picture.By {
	case "device":
		where = "this device"
	case "account":
		where = "account"
	}
	return accessView{Real: real, Forced: word + " · " + where}
}
