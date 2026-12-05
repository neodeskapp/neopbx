package engine

// These are the parts of a call that applications of other packages use:
// the journal's segments, values kept with the call, the routing data and
// sending the call on to a destination.

// OpenSegment starts a stretch of the call in the journal, such as the
// time in an IVR menu. target is what the stretch is about. An open
// segment ends first.
func (c *Call) OpenSegment(kind string, target Ref) {
	c.openSegment(kind, "", "")
	c.rec.Segments[c.segment].Target = target
}

// CloseSegment ends the open segment with a result and a detail, such as
// "key" and the key pressed. It does nothing when no segment is open.
func (c *Call) CloseSegment(result, detail string) {
	if c.segment >= 0 && detail != "" {
		c.rec.Segments[c.segment].Detail = detail
	}
	c.closeSegment(result)
}

// The keys of values the engine and its applications share.
const (
	// ValueLanguage is the caller's language (a code such as "de"), as a
	// menu chose it by key or by the caller's number. Prompts play in it
	// first.
	ValueLanguage = "language"
)

// Value returns a value kept with the call, "" when there is none.
func (c *Call) Value(key string) string { return c.values[key] }

// SetValue keeps a value with the call while it lasts.
func (c *Call) SetValue(key, value string) {
	if c.values == nil {
		c.values = map[string]string{}
	}
	c.values[key] = value
}

// SendTo sends the call to a destination through the registry
// (Config.Destinations): the destination's application takes the call
// and the current one leaves. A destination that does not resolve ends
// the call with no_route.
func (c *Call) SendTo(ref Ref) { c.sendTo(ref) }

// Routing returns the routing data now; nil when the engine routes
// internal calls only or the data cannot be read.
func (c *Call) Routing() *Routing {
	ctx, cancel := c.e.command()
	defer cancel()
	r, err := c.e.routing(ctx)
	if err != nil {
		return nil
	}
	return r
}

// CallerNumber is the caller's number: E.164 for a call from the outside
// world ("" when it was hidden), the extension for an internal call.
func (c *Call) CallerNumber() string {
	if c.rec.Direction == DirectionInbound {
		if c.rec.Anonymous {
			return ""
		}
		return c.rec.From.Number
	}
	if c.rec.From.Extension != "" {
		return c.rec.From.Extension
	}
	return c.rec.From.Number
}

// DepartmentID is the department the call belongs to: the DID's for a
// call from the outside world, the caller's extension's otherwise.
func (c *Call) DepartmentID() string { return c.rec.DepartmentID }
