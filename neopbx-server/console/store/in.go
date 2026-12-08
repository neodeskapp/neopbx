package store

import "strings"

// In is the list of an IN condition for the values, with its arguments:
// "(?,?,?)" for three. An empty list gives "(NULL)", which matches
// nothing, so the query stays valid.
func In[T any](values []T) (string, []any) {
	if len(values) == 0 {
		return "(NULL)", nil
	}
	args := make([]any, len(values))
	for i, v := range values {
		args[i] = v
	}
	return "(" + strings.TrimSuffix(strings.Repeat("?,", len(values)), ",") + ")", args
}
