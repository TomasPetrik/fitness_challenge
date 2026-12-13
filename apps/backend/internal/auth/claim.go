package auth

const (
	claimSignIn = "sign-in"
	claimAttach = "attach"
	claimAbsorb = "absorb"
	claimReject = "reject"
)

// claimKind decides what a verified purchase email does to the phone that
// sent the code. An empty purchase account folds into the signed-in account.
// An account that already has a sign-in stays separate.
func claimKind(currentID, ownerID string, ownerSessions int) string {
	if currentID == "" {
		return claimSignIn
	}
	if ownerID == "" || ownerID == currentID {
		return claimAttach
	}
	if ownerSessions > 0 {
		return claimReject
	}
	return claimAbsorb
}
