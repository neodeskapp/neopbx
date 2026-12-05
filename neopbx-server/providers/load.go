package providers

import (
	"bytes"
	"embed"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"path"
	"strings"
	"sync"
)

//go:embed templates/*/*.json
var templates embed.FS

var readSchema = sync.OnceValues(func() (*schemaRule, error) {
	var schema schemaRule
	decoder := json.NewDecoder(bytes.NewReader(schemaJSON))
	decoder.DisallowUnknownFields()

	// The dialect and title are standard metadata, separate from the rules.
	var document struct {
		Dialect string `json:"$schema"`
		Title   string `json:"title"`
		schemaRule
	}
	if err := decoder.Decode(&document); err != nil {
		return nil, err
	}
	schema = document.schemaRule
	return &schema, schema.prepare()
})

// readValue keeps JSON numbers intact and refuses duplicate property names.
func readValue(decoder *json.Decoder) (any, error) {
	token, err := decoder.Token()
	if err != nil {
		return nil, err
	}
	switch token {
	case json.Delim('{'):
		object := map[string]any{}
		for decoder.More() {
			key, err := decoder.Token()
			if err != nil {
				return nil, err
			}
			name := key.(string)
			if _, exists := object[name]; exists {
				return nil, fmt.Errorf("duplicate field %q", name)
			}
			value, err := readValue(decoder)
			if err != nil {
				return nil, err
			}
			object[name] = value
		}
		_, err := decoder.Token()
		return object, err
	case json.Delim('['):
		items := []any{}
		for decoder.More() {
			value, err := readValue(decoder)
			if err != nil {
				return nil, err
			}
			items = append(items, value)
		}
		_, err := decoder.Token()
		return items, err
	default:
		return token, nil
	}
}

// Decode reads one template and checks its schema, references and settings.
func Decode(data []byte) (Template, error) {
	schema, err := readSchema()
	if err != nil {
		return Template{}, fmt.Errorf("provider template schema: %w", err)
	}
	decoder := json.NewDecoder(bytes.NewReader(data))
	decoder.UseNumber()
	value, err := readValue(decoder)
	if err != nil {
		return Template{}, err
	}
	if _, err := decoder.Token(); !errors.Is(err, io.EOF) {
		return Template{}, errors.New("expected exactly one provider template")
	}
	if err := schema.check(schema.Definitions, value, "template"); err != nil {
		return Template{}, err
	}
	var t Template
	if err := json.Unmarshal(data, &t); err != nil {
		return Template{}, err
	}
	if err := t.check(value.(map[string]any)); err != nil {
		return Template{}, err
	}
	return t, nil
}

// Validate checks a template built or changed by a caller.
func (t Template) Validate() error {
	data, err := json.Marshal(t)
	if err != nil {
		return err
	}
	_, err = Decode(data)
	return err
}

type catalog struct {
	byID      map[string]string
	byCountry map[string][]string
}

var readCatalog = sync.OnceValues(func() (catalog, error) { return loadCatalog(templates) })

func loadCatalog(files fs.FS) (catalog, error) {
	c := catalog{byID: map[string]string{}, byCountry: map[string][]string{}}
	names, err := fs.Glob(files, "templates/*/*.json")
	if err != nil {
		return catalog{}, err
	}
	if len(names) == 0 {
		return catalog{}, errors.New("no embedded provider templates")
	}
	for _, name := range names {
		data, err := fs.ReadFile(files, name)
		if err != nil {
			return catalog{}, err
		}
		t, err := Decode(data)
		if err != nil {
			return catalog{}, fmt.Errorf("%s: %w", name, err)
		}
		if other, ok := c.byID[t.ID]; ok {
			return catalog{}, fmt.Errorf("%s: provider id already used in %s", name, other)
		}
		if name != path.Join("templates", strings.ToLower(t.Country), t.ID+".json") {
			return catalog{}, fmt.Errorf("%s: path must match the country and id", name)
		}
		c.byID[t.ID] = name
		c.byCountry[t.Country] = append(c.byCountry[t.Country], name)
	}
	return c, nil
}

// List returns the templates for a country in ID order. Country is
// case-insensitive. An empty country lists all templates in path order.
func List(country string) ([]Template, error) {
	c, err := readCatalog()
	if err != nil {
		return nil, err
	}
	names := c.byCountry[strings.ToUpper(country)]
	if country == "" {
		names, err = fs.Glob(templates, "templates/*/*.json")
		if err != nil {
			return nil, err
		}
	}
	result := make([]Template, 0, len(names))
	for _, name := range names {
		t, err := readTemplate(name)
		if err != nil {
			return nil, err
		}
		result = append(result, t)
	}
	return result, nil
}

// Get returns the product with the given ID, or an error wrapping fs.ErrNotExist.
func Get(id string) (Template, error) {
	c, err := readCatalog()
	if err != nil {
		return Template{}, err
	}
	name, ok := c.byID[id]
	if !ok {
		return Template{}, fmt.Errorf("provider %q: %w", id, fs.ErrNotExist)
	}
	return readTemplate(name)
}

func readTemplate(name string) (Template, error) {
	data, err := templates.ReadFile(name)
	if err != nil {
		return Template{}, err
	}
	var t Template
	// The immutable catalog files have already been validated.
	err = json.Unmarshal(data, &t)
	return t, err
}
