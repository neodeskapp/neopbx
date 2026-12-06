package reports

import (
	"context"
	"database/sql"
	"fmt"
	"math"
	"strconv"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// query is one run of a report: the database, the parameters, the
// departments the reader reaches and the page. Its helpers write SQL for
// the database at hand.
//
// Every value a report writes into its SQL comes from the code or from a
// parameter Parse checked (ids are numbers, words come from fixed lists,
// times are formatted here), so the queries take no arguments.
type query struct {
	ctx    context.Context
	db     *store.DB
	pg     bool
	def    *Definition
	p      Params
	scope  access.Scope
	limit  int
	offset int
	now    time.Time
}

// ts is a time as an SQL literal the time columns compare with.
func (q *query) ts(t time.Time) string {
	v := httpx.ISOTime(t.UTC())
	if q.pg {
		return "TIMESTAMPTZ '" + v + "'"
	}
	return "'" + v + "'"
}

// from and to are the period's bounds as literals.
func (q *query) from() string { return q.ts(q.p.From()) }
func (q *query) to() string   { return q.ts(q.p.To()) }

// period is a condition on a time column: inside the period.
func (q *query) period(col string) string {
	return col + " >= " + q.from() + " AND " + col + " < " + q.to()
}

// inScope is a condition on a department column for the reader's
// departments.
func (q *query) inScope(col string) string {
	if q.scope.All {
		return "1=1"
	}
	if len(q.scope.IDs) == 0 {
		return "1=0"
	}
	ids := make([]string, len(q.scope.IDs))
	for i, id := range q.scope.IDs {
		ids[i] = strconv.FormatInt(id, 10)
	}
	return col + " IN (" + strings.Join(ids, ", ") + ")"
}

// id is a number as an SQL literal.
func id(n int64) string { return strconv.FormatInt(n, 10) }

// idText is a number as an SQL text literal, for the journal's text ids.
func idText(n int64) string { return "'" + strconv.FormatInt(n, 10) + "'" }

// word is a checked word as an SQL text literal.
func word(s string) string { return "'" + strings.ReplaceAll(s, "'", "''") + "'" }

// text casts an integer id column to text, to compare with the journal.
func (q *query) text(col string) string { return "CAST(" + col + " AS TEXT)" }

// sum is the sum of an integer expression, 0 for none.
func (q *query) sum(expr string) string {
	return "CAST(COALESCE(SUM(" + expr + "), 0) AS BIGINT)"
}

// count counts the rows a condition holds for.
func (q *query) count(cond string) string {
	return "CAST(COALESCE(SUM(CASE WHEN " + cond + " THEN 1 ELSE 0 END), 0) AS BIGINT)"
}

// max is the largest value of an integer expression, 0 for none.
func (q *query) max(expr string) string {
	return "CAST(COALESCE(MAX(" + expr + "), 0) AS BIGINT)"
}

// ms is the milliseconds from a to b, two time expressions.
func (q *query) ms(a, b string) string {
	if q.pg {
		return "CAST(ROUND(EXTRACT(EPOCH FROM (" + b + ") - (" + a + ")) * 1000) AS BIGINT)"
	}
	return "CAST(ROUND((julianday(" + b + ") - julianday(" + a + ")) * 86400000.0) AS INTEGER)"
}

// greatest and least of two time expressions.
func (q *query) greatest(a, b string) string {
	if q.pg {
		return "GREATEST(" + a + ", " + b + ")"
	}
	return "MAX(" + a + ", " + b + ")"
}

func (q *query) least(a, b string) string {
	if q.pg {
		return "LEAST(" + a + ", " + b + ")"
	}
	return "MIN(" + a + ", " + b + ")"
}

// json is the text of a member of a JSON object in a text column.
func (q *query) json(col, key string) string {
	if q.pg {
		return "(" + col + "::jsonb ->> " + word(key) + ")"
	}
	return "json_extract(" + col + ", " + word("$."+key) + ")"
}

// utcOffset is the reader's offset from UTC in seconds at the time in col,
// over the period: a CASE over the changes of the time zone in it.
func (q *query) utcOffset(col string) string {
	loc := q.p.Location
	from, to := q.p.From().Add(-48*time.Hour), q.p.To().Add(48*time.Hour)
	type stretch struct {
		end    time.Time
		offset int
	}
	var parts []stretch
	t := from
	for i := 0; i < 64 && t.Before(to); i++ {
		_, off := t.In(loc).Zone()
		_, end := t.In(loc).ZoneBounds()
		if end.IsZero() || !end.Before(to) {
			parts = append(parts, stretch{offset: off})
			break
		}
		parts = append(parts, stretch{end: end, offset: off})
		t = end
	}
	if len(parts) == 1 {
		return strconv.Itoa(parts[0].offset)
	}
	var b strings.Builder
	b.WriteString("(CASE")
	for _, s := range parts[:len(parts)-1] {
		fmt.Fprintf(&b, " WHEN %s < %s THEN %d", col, q.ts(s.end), s.offset)
	}
	fmt.Fprintf(&b, " ELSE %d END)", parts[len(parts)-1].offset)
	return b.String()
}

// local formats the time in col in the reader's time zone: format is a
// strftime pattern of %Y, %m, %d, %H and %w (weekday, 0 is Sunday).
func (q *query) local(col, format string) string {
	off := q.utcOffset(col)
	if q.pg {
		pg := strings.NewReplacer("%Y", "YYYY", "%m", "MM", "%d", "DD", "%H", "HH24", "%w", "D").Replace(format)
		expr := "to_char((" + col + " AT TIME ZONE 'UTC') + (" + off + ") * INTERVAL '1 second', " + word(pg) + ")"
		if format == "%w" {
			// to_char's D is 1 for Sunday
			return "CAST(CAST(" + expr + " AS INTEGER) - 1 AS TEXT)"
		}
		return expr
	}
	return "strftime(" + word(format) + ", " + col + ", " + off + " || ' seconds')"
}

// localInt is local as an integer: an hour or a weekday.
func (q *query) localInt(col, format string) string {
	return "CAST(" + q.local(col, format) + " AS INTEGER)"
}

// bucket is the period bucket of the time in col for group_by: an hour
// ("2026-12-07 09") or a day ("2026-12-07"); weeks and months fold from
// days in Go.
func (q *query) bucket(col string) string {
	if q.p.GroupBy == "hour" {
		return q.local(col, "%Y-%m-%d %H")
	}
	return q.local(col, "%Y-%m-%d")
}

// readRows runs a query and reads its rows, each column by its name.
func (q *query) readRows(sqlText string) ([]Row, error) {
	rows, err := q.db.Query(q.ctx, sqlText)
	if err != nil {
		return nil, fmt.Errorf("reports %s: %w", q.def.ID, err)
	}
	defer rows.Close()
	names, err := rows.Columns()
	if err != nil {
		return nil, err
	}
	types := map[string]ColumnType{}
	for _, c := range q.def.Columns {
		types[c.Key] = c.Type
	}
	var out []Row
	for rows.Next() {
		vals := make([]any, len(names))
		ptrs := make([]any, len(names))
		for i := range vals {
			ptrs[i] = &vals[i]
		}
		if err := rows.Scan(ptrs...); err != nil {
			return nil, err
		}
		r := Row{}
		for i, n := range names {
			r[n] = normalize(vals[i], types[n])
		}
		out = append(out, r)
	}
	return out, rows.Err()
}

// readCount runs a query that answers one number.
func (q *query) readCount(sqlText string) (int, error) {
	var n int64
	if err := q.db.QueryRow(q.ctx, sqlText).Scan(&n); err != nil {
		if err == sql.ErrNoRows {
			return 0, nil
		}
		return 0, fmt.Errorf("reports %s: %w", q.def.ID, err)
	}
	return int(n), nil
}

// page is the LIMIT and OFFSET of a list report.
func (q *query) page() string { return fmt.Sprintf(" LIMIT %d OFFSET %d", q.limit, q.offset) }

// normalize turns a value the driver read into the row's form: int64,
// float64, string or nil, by the column's type.
func normalize(v any, t ColumnType) any {
	switch x := v.(type) {
	case nil:
		return nil
	case []byte:
		v = string(x)
	case time.Time:
		v = httpx.ISOTime(x.UTC())
	case int32:
		v = int64(x)
	case int:
		v = int64(x)
	case float32:
		v = float64(x)
	}
	switch t {
	case TypeCount, TypeDurationMS, TypeHour, TypeWeekday, TypeSeconds, TypeMinutes:
		return asInt(v)
	case TypePercent:
		return asFloat(v)
	case TypeText, TypeWord, TypeNumber, TypePeriod, TypeTime:
		switch x := v.(type) {
		case string:
			if t == TypeTime {
				return normalTime(x)
			}
			return x
		case int64:
			return strconv.FormatInt(x, 10)
		case float64:
			return strconv.FormatFloat(x, 'f', -1, 64)
		}
	}
	return v
}

// normalTime writes a time read from SQLite in the API's form.
func normalTime(s string) string {
	if t, err := time.Parse(time.RFC3339Nano, s); err == nil {
		return httpx.ISOTime(t.UTC())
	}
	return s
}

func asInt(v any) any {
	switch x := v.(type) {
	case int64:
		return x
	case float64:
		return int64(math.Round(x))
	case string:
		if n, err := strconv.ParseInt(x, 10, 64); err == nil {
			return n
		}
		if f, err := strconv.ParseFloat(x, 64); err == nil {
			return int64(math.Round(f))
		}
	case bool:
		if x {
			return int64(1)
		}
		return int64(0)
	}
	return nil
}

func asFloat(v any) any {
	switch x := v.(type) {
	case int64:
		return float64(x)
	case float64:
		return x
	case string:
		if f, err := strconv.ParseFloat(x, 64); err == nil {
			return f
		}
	}
	return nil
}

// num reads a number of a row, 0 for none.
func num(r Row, key string) float64 {
	switch x := r[key].(type) {
	case int64:
		return float64(x)
	case float64:
		return x
	}
	return 0
}

// str reads a text of a row.
func str(r Row, key string) string {
	if s, ok := r[key].(string); ok {
		return s
	}
	return ""
}

// percent is part of whole in percent with one decimal, nil when whole
// is 0.
func percent(part, whole float64) any {
	if whole <= 0 {
		return nil
	}
	return math.Round(part/whole*1000) / 10
}

// avg is sum divided by n, rounded to a whole number, nil when n is 0.
func avg(sum, n float64) any {
	if n <= 0 {
		return nil
	}
	return int64(math.Round(sum / n))
}

// derivePercent and deriveAvg make Derive functions from column keys.
func derivePercent(part, whole string) func(Row) any {
	return func(r Row) any { return percent(num(r, part), num(r, whole)) }
}

func deriveAvg(sum, n string) func(Row) any {
	return func(r Row) any { return avg(num(r, sum), num(r, n)) }
}
