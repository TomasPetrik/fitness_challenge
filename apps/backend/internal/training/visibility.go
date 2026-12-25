package training

// visibleScope is the trainings WHERE fragment for list/get. History belongs
// to the signed-in user. A phone id never grants access to another account.
func visibleScope(userID string) (string, []any) {
	if userID == "" {
		return `1 = 0`, nil
	}
	return `user_id = ?`, []any{userID}
}
