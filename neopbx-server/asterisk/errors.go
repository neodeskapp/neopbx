package asterisk

import (
	"errors"
	"strconv"
)

// The kinds of error a Port returns. Compare with errors.Is.
var (
	// ErrNotFound: the channel, bridge, playback, recording or endpoint
	// does not exist (any more).
	ErrNotFound = errors.New("asterisk: not found")
	// ErrNotInApplication: the channel or bridge is not in the NeoPBX
	// application, so it cannot be controlled.
	ErrNotInApplication = errors.New("asterisk: not in the application")
	// ErrConflict: an object with that id exists already, or the object
	// is busy (a recording with that name runs).
	ErrConflict = errors.New("asterisk: conflict")
	// ErrInvalidState: the object exists but cannot do this now, such as
	// answering a channel that is already up.
	ErrInvalidState = errors.New("asterisk: invalid state")
	// ErrInvalid: the request itself is wrong (missing or bad
	// parameters, unknown format, unknown endpoint).
	ErrInvalid = errors.New("asterisk: invalid request")
	// ErrUnavailable: Asterisk cannot be reached or did not answer in
	// time. Nothing is known about whether the operation happened.
	ErrUnavailable = errors.New("asterisk: unavailable")
	// ErrNotImplemented: this implementation does not offer the
	// operation.
	ErrNotImplemented = errors.New("asterisk: not implemented")
	// ErrFailed: Asterisk tried and failed for another reason.
	ErrFailed = errors.New("asterisk: failed")
)

// Error is the error a Port returns. It wraps one of the kinds above.
type Error struct {
	// Op is the operation, such as "answer channel".
	Op string
	// Kind is one of the Err values above.
	Kind error
	// Status is the HTTP status of an ARI answer, or 0.
	Status int
	// Message is what Asterisk said, if anything.
	Message string
	// Err is an underlying error such as a network error, if any.
	Err error
}

func (e *Error) Error() string {
	s := e.Op + ": " + e.Kind.Error()
	if e.Status != 0 {
		s += " (" + strconv.Itoa(e.Status)
		if e.Message != "" {
			s += " " + e.Message
		}
		s += ")"
	} else if e.Message != "" {
		s += " (" + e.Message + ")"
	}
	if e.Err != nil {
		s += ": " + e.Err.Error()
	}
	return s
}

// Is reports whether target is the error's kind.
func (e *Error) Is(target error) bool { return target == e.Kind }

// Unwrap returns the underlying error.
func (e *Error) Unwrap() error { return e.Err }

// NewError returns an *Error of the given kind.
func NewError(op string, kind error, message string) *Error {
	return &Error{Op: op, Kind: kind, Message: message}
}

// NotImplemented returns the error for an operation an implementation does
// not offer.
func NotImplemented(op string) *Error {
	return &Error{Op: op, Kind: ErrNotImplemented}
}
