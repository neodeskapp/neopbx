package expr

import (
	"errors"
	"fmt"
)

// The codes of errors. The API names them, and the console has a sentence
// for each (server.callflows.problem.<code>).
const (
	CodeEmpty           = "expr_empty"
	CodeUnexpected      = "expr_unexpected"
	CodeUnexpectedEnd   = "expr_unexpected_end"
	CodeBadNumber       = "expr_bad_number"
	CodeUnterminated    = "expr_unterminated"
	CodeBadEscape       = "expr_bad_escape"
	CodeUnknownName     = "expr_unknown_name"
	CodeUnknownFunction = "expr_unknown_function"
	CodeArgs            = "expr_arguments"
	CodeType            = "expr_type"
	CodeTooLong         = "expr_too_long"
	CodeTooDeep         = "expr_too_deep"
	CodeSecret          = "expr_secret"
	// Errors only a running flow meets.
	CodeDivZero       = "expr_division_by_zero"
	CodeNotANumber    = "expr_not_a_number"
	CodeStringTooLong = "expr_string_too_long"
)

// Codes lists every code, so a test can check each has its sentence.
var Codes = []string{CodeEmpty, CodeUnexpected, CodeUnexpectedEnd, CodeBadNumber, CodeUnterminated, CodeBadEscape,
	CodeUnknownName, CodeUnknownFunction, CodeArgs, CodeType, CodeTooLong, CodeTooDeep, CodeSecret, CodeDivZero,
	CodeNotANumber, CodeStringTooLong}

// Error is a mistake in an expression, or a failure while it runs.
type Error struct {
	Code string
	// Pos is the byte offset in the expression the mistake is at; -1 when
	// it is about the whole expression.
	Pos int
	// Arg is what the mistake is about: the token, the name, the function.
	Arg string
	// Want and Got are the types or counts of a type or argument error.
	Want, Got string
}

func (e *Error) Error() string {
	msg := e.Code
	if e.Arg != "" {
		msg += " " + fmt.Sprintf("%q", e.Arg)
	}
	if e.Want != "" || e.Got != "" {
		msg += fmt.Sprintf(" (want %s, got %s)", e.Want, e.Got)
	}
	if e.Pos >= 0 {
		msg += fmt.Sprintf(" at %d", e.Pos)
	}
	return "expr: " + msg
}

func errorAt(pos int, code, arg string) *Error { return &Error{Code: code, Pos: pos, Arg: arg} }

// AsError returns the *Error in err.
func AsError(err error) (*Error, bool) {
	var e *Error
	ok := errors.As(err, &e)
	return e, ok
}
