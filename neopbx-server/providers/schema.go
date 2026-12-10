package providers

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"fmt"
	"net/netip"
	"net/url"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"
)

//go:embed template.schema.json
var schemaJSON []byte

// schemaRule implements the keywords used in template.schema.json.
type schemaRule struct {
	Type                 string                 `json:"type"`
	Ref                  string                 `json:"$ref"`
	Definitions          map[string]*schemaRule `json:"$defs"`
	Properties           map[string]*schemaRule `json:"properties"`
	Required             []string               `json:"required"`
	AdditionalProperties json.RawMessage        `json:"additionalProperties"`
	PropertyNames        *schemaRule            `json:"propertyNames"`
	Items                *schemaRule            `json:"items"`
	Enum                 []json.RawMessage      `json:"enum"`
	Pattern              string                 `json:"pattern"`
	Format               string                 `json:"format"`
	MinLength            int                    `json:"minLength"`
	MaxLength            int                    `json:"maxLength"`
	Minimum              *int64                 `json:"minimum"`
	Maximum              *int64                 `json:"maximum"`
	MinItems             int                    `json:"minItems"`
	UniqueItems          bool                   `json:"uniqueItems"`
	MinProperties        int                    `json:"minProperties"`

	pattern    *regexp.Regexp
	additional *schemaRule
}

func (r *schemaRule) prepare() error {
	if r == nil {
		return nil
	}
	if r.Pattern != "" {
		pattern, err := regexp.Compile(r.Pattern)
		if err != nil {
			return err
		}
		r.pattern = pattern
	}
	if len(r.AdditionalProperties) > 0 && !bytes.Equal(r.AdditionalProperties, []byte("false")) {
		if err := json.Unmarshal(r.AdditionalProperties, &r.additional); err != nil {
			return err
		}
	}
	for _, children := range []map[string]*schemaRule{r.Properties, r.Definitions} {
		for _, child := range children {
			if err := child.prepare(); err != nil {
				return err
			}
		}
	}
	for _, child := range []*schemaRule{r.Items, r.PropertyNames, r.additional} {
		if err := child.prepare(); err != nil {
			return err
		}
	}
	return nil
}

func (r *schemaRule) check(defs map[string]*schemaRule, value any, field string) error {
	fail := func(problem string) error { return fmt.Errorf("%s: %s", field, problem) }
	if r.Ref != "" {
		ref := defs[strings.TrimPrefix(r.Ref, "#/$defs/")]
		if ref == nil {
			return fail("unknown schema reference " + r.Ref)
		}
		return ref.check(defs, value, field)
	}
	switch r.Type {
	case "object":
		object, ok := value.(map[string]any)
		if !ok || len(object) < r.MinProperties {
			return fail("expected an object with enough properties")
		}
		for _, key := range r.Required {
			if _, ok := object[key]; !ok {
				return fail("missing required field " + key)
			}
		}
		for key, item := range object {
			if r.PropertyNames != nil {
				if err := r.PropertyNames.check(defs, key, field); err != nil {
					return err
				}
			}
			rule := r.Properties[key]
			if rule == nil {
				rule = r.additional
			}
			if rule == nil {
				return fail("unknown field " + key)
			}
			if err := rule.check(defs, item, field+"/"+key); err != nil {
				return err
			}
		}
	case "array":
		items, ok := value.([]any)
		if !ok || len(items) < r.MinItems {
			return fail("expected an array with enough items")
		}
		seen := map[string]bool{}
		for i, item := range items {
			if err := r.Items.check(defs, item, field+"/"+strconv.Itoa(i)); err != nil {
				return err
			}
			if r.UniqueItems {
				key, _ := json.Marshal(item)
				if seen[string(key)] {
					return fail("duplicate array item")
				}
				seen[string(key)] = true
			}
		}
	case "string":
		value, ok := value.(string)
		length := utf8.RuneCountInString(value)
		if !ok || length < r.MinLength || (r.MaxLength > 0 && length > r.MaxLength) || strings.TrimSpace(value) != value || length == 0 {
			return fail("invalid string")
		}
		if r.pattern != nil && !r.pattern.MatchString(value) {
			return fail("does not match " + r.Pattern)
		}
		switch r.Format {
		case "uri":
			u, err := url.Parse(value)
			if err != nil || u.Hostname() == "" || u.User != nil || (u.Scheme != "https" && u.Scheme != "http") {
				return fail("expected a public HTTP(S) URL")
			}
		case "host":
			// A host name, an IPv4 address, or an IPv6 address without
			// brackets or zone.
			if strings.Contains(value, ":") {
				if ip, err := netip.ParseAddr(value); err != nil || !ip.Is6() || ip.Zone() != "" {
					return fail("expected a host name or an IP address")
				}
			}
		case "date":
			if _, err := time.Parse(time.DateOnly, value); err != nil {
				return fail("expected a calendar date (YYYY-MM-DD)")
			}
		}
	case "integer":
		number, ok := value.(json.Number)
		n, err := number.Int64()
		if !ok || err != nil || (r.Minimum != nil && n < *r.Minimum) || (r.Maximum != nil && n > *r.Maximum) {
			return fail("expected an integer in range")
		}
	case "boolean":
		if _, ok := value.(bool); !ok {
			return fail("expected a boolean")
		}
	default:
		return fail("unsupported schema type " + r.Type)
	}
	if len(r.Enum) > 0 {
		encoded, _ := json.Marshal(value)
		if !slices.ContainsFunc(r.Enum, func(entry json.RawMessage) bool { return bytes.Equal(encoded, entry) }) {
			return fail("unknown value " + string(encoded))
		}
	}
	return nil
}
