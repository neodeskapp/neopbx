package reports

import (
	"strings"
)

// Column helpers.
func keyCol(k string, t ColumnType) Column { return Column{Key: k, Type: t} }
func sumCol(k string, t ColumnType) Column { return Column{Key: k, Type: t, Agg: AggSum} }
func maxCol(k string, t ColumnType) Column { return Column{Key: k, Type: t, Agg: AggMax} }
func hiddenSum(k string) Column            { return Column{Key: k, Type: TypeCount, Agg: AggSum, Hidden: true} }
func derivedCol(k string, t ColumnType, fn func(Row) any) Column {
	return Column{Key: k, Type: t, Agg: AggDerived, Derive: fn}
}

// The classes of a call by its outcome (docs/reports.md): answered, missed
// (nobody answered, busy, not reachable), abandoned (the caller hung up
// first) and failed (refused, no route, any other failure).
const (
	condAnswered  = "c.outcome = 'answered'"
	condAbandoned = "c.outcome = 'cancelled'"
	condMissed    = "c.outcome IN ('no_answer', 'busy', 'unavailable')"
	condFailed    = "c.outcome NOT IN ('answered', 'cancelled', 'no_answer', 'busy', 'unavailable')"
)

// notCalls are journal entries that are no calls: dial codes and pickup
// codes that found nothing.
const notCalls = "c.outcome NOT IN ('feature', 'nothing_to_pick_up', 'pickup_refused')"

// callFields are the columns of a call the measures read, for a subquery
// aliased c.
const callFields = "c.id, c.outcome, c.direction, c.ring_ms, c.talk_ms"

// callWhere is the condition every call report starts from: calls that
// started in the period and ended, no dial codes, in the reader's
// departments, with the filters the report takes. dept names the column
// the department filter and the scope apply to: "" for the call's, "-"
// for none (the report scopes by another table).
func (q *query) callWhere(dept string) string {
	if dept == "" {
		dept = "c.department_id"
	}
	w := []string{q.period("c.started_at"), "c.ended_at IS NOT NULL", notCalls}
	if dept != "-" {
		w = append(w, q.inScope(dept))
		if q.p.Department != 0 {
			w = append(w, dept+" = "+id(q.p.Department))
		}
	}
	if q.p.Direction != "" {
		w = append(w, "c.direction = "+word(q.p.Direction))
	}
	if q.p.Trunk != 0 {
		w = append(w, "c.trunk_id = "+idText(q.p.Trunk))
	}
	if q.p.Extension != 0 && dept != "-" {
		e := idText(q.p.Extension)
		w = append(w, "(c.from_extension_id = "+e+" OR c.to_extension_id = "+e+" OR c.answered_extension_id = "+e+")")
	}
	switch q.p.Outcome {
	case "answered":
		w = append(w, condAnswered)
	case "missed":
		w = append(w, condMissed)
	case "abandoned":
		w = append(w, condAbandoned)
	case "failed":
		w = append(w, condFailed)
	}
	return strings.Join(w, " AND ")
}

// callMeasures are the numbers of a group of calls.
func (q *query) callMeasures() string {
	return strings.Join([]string{
		q.count("1=1") + " AS calls",
		q.count(condAnswered) + " AS answered",
		q.count(condMissed) + " AS missed",
		q.count(condAbandoned) + " AS abandoned",
		q.count(condFailed) + " AS failed",
		q.sum("CASE WHEN "+condAnswered+" THEN c.ring_ms ELSE 0 END") + " AS ring_ms_sum",
		q.max("CASE WHEN "+condAnswered+" THEN c.ring_ms ELSE 0 END") + " AS ring_ms_max",
		q.sum("c.talk_ms") + " AS talk_ms",
		q.max("c.talk_ms") + " AS talk_ms_max",
	}, ", ")
}

// directionCounts count a group's calls by direction.
func (q *query) directionCounts() string {
	return strings.Join([]string{
		q.count("c.direction = 'inbound'") + " AS inbound",
		q.count("c.direction = 'outbound'") + " AS outbound",
		q.count("c.direction = 'internal'") + " AS internal",
		q.count("c.direction = 'emergency'") + " AS emergency",
	}, ", ")
}

// callColumns are the columns of callMeasures.
func callColumns() []Column {
	return []Column{
		sumCol("calls", TypeCount), sumCol("answered", TypeCount), sumCol("missed", TypeCount),
		sumCol("abandoned", TypeCount), sumCol("failed", TypeCount),
		derivedCol("answered_percent", TypePercent, derivePercent("answered", "calls")),
		hiddenSum("ring_ms_sum"),
		derivedCol("ring_ms_avg", TypeDurationMS, deriveAvg("ring_ms_sum", "answered")),
		sumCol("talk_ms", TypeDurationMS),
		derivedCol("talk_ms_avg", TypeDurationMS, deriveAvg("talk_ms", "answered")),
		maxCol("talk_ms_max", TypeDurationMS),
	}
}

func directionColumns() []Column {
	return []Column{sumCol("inbound", TypeCount), sumCol("outbound", TypeCount), sumCol("internal", TypeCount), sumCol("emergency", TypeCount)}
}

func cols(groups ...[]Column) []Column {
	var out []Column
	for _, g := range groups {
		out = append(out, g...)
	}
	return out
}

// byText orders rows by text columns.
func byText(keys ...string) func(a, b Row) bool {
	return func(a, b Row) bool {
		for _, k := range keys {
			if x, y := str(a, k), str(b, k); x != y {
				return x < y
			}
		}
		return false
	}
}

// byNumber orders rows by a number column.
func byNumber(k string) func(a, b Row) bool {
	return func(a, b Row) bool { return num(a, k) < num(b, k) }
}

// byInternalNumber orders rows by internal numbers in text columns.
func byInternalNumber(keys ...string) func(a, b Row) bool {
	return func(a, b Row) bool {
		for _, k := range keys {
			if x, y := str(a, k), str(b, k); x != y {
				return numberLess(x, y)
			}
		}
		return false
	}
}

// directionOrder is the order directions are shown in.
var directionOrder = map[string]int{"internal": 0, "inbound": 1, "outbound": 2, "emergency": 3}

func byDirection(a, b Row) bool {
	return directionOrder[str(a, "direction")] < directionOrder[str(b, "direction")]
}

func fillDirections(def **Definition) func(q *query, rows []Row) []Row {
	return func(q *query, rows []Row) []Row {
		have := map[string]bool{}
		for _, r := range rows {
			have[str(r, "direction")] = true
		}
		for _, d := range Directions {
			if !have[d] && (q.p.Direction == "" || q.p.Direction == d) {
				rows = append(rows, zeroRow(*def, Row{"direction": d}))
			}
		}
		return rows
	}
}

// grouped reads the measures of the calls grouped by an expression of
// the call (an hour, a weekday, a period bucket) as key.
func (q *query) grouped(expr, key string) ([]Row, error) {
	return q.readRows(`SELECT ` + key + `, ` + q.directionCounts() + `, ` + q.callMeasures() + ` FROM (SELECT ` + expr + ` AS ` + key +
		`, ` + callFields + ` FROM calls c WHERE ` + q.callWhere("") + `) c GROUP BY ` + key)
}

func init() {
	var byDir, ringTalk *Definition
	byDir = &Definition{
		ID: "calls_by_direction", Group: "calls",
		Params:  []Param{ParamDepartment, ParamExtension, ParamTrunk},
		Columns: cols([]Column{keyCol("direction", TypeWord)}, callColumns()),
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.readRows(`SELECT c.direction AS direction, ` + q.callMeasures() +
				` FROM calls c WHERE ` + q.callWhere("") + ` GROUP BY c.direction`)
			return rows, len(rows), err
		},
		sort: byDirection,
	}
	byDir.fill = fillDirections(&byDir)
	register(byDir)

	register(&Definition{
		ID: "calls_by_department", Group: "calls",
		Params:  []Param{ParamDepartment, ParamDirection, ParamTrunk},
		Columns: cols([]Column{keyCol("department_id", TypeText), keyCol("department", TypeText)}, directionColumns(), callColumns()),
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.readRows(`SELECT ` + q.text("c.department_id") + ` AS department_id, COALESCE(MAX(d.name), '') AS department, ` +
				q.directionCounts() + `, ` + q.callMeasures() + ` FROM calls c LEFT JOIN departments d ON d.id = c.department_id WHERE ` +
				q.callWhere("") + ` GROUP BY c.department_id`)
			return rows, len(rows), err
		},
		sort: byText("department"),
	})

	register(&Definition{
		ID: "calls_by_extension", Group: "calls",
		Params: []Param{ParamDepartment, ParamExtension, ParamDirection},
		Columns: []Column{
			keyCol("extension_id", TypeText), keyCol("extension", TypeText), keyCol("name", TypeText), keyCol("department", TypeText),
			sumCol("received", TypeCount), sumCol("answered", TypeCount),
			derivedCol("missed", TypeCount, func(r Row) any { return int64(num(r, "received") - num(r, "answered")) }),
			derivedCol("answered_percent", TypePercent, derivePercent("answered", "received")),
			sumCol("made", TypeCount), sumCol("made_answered", TypeCount),
			hiddenSum("ring_ms_sum"),
			derivedCol("ring_ms_avg", TypeDurationMS, deriveAvg("ring_ms_sum", "answered")),
			sumCol("talk_ms", TypeDurationMS),
			derivedCol("talk_ms_avg", TypeDurationMS, func(r Row) any {
				return avg(num(r, "talk_ms"), num(r, "answered")+num(r, "made_answered"))
			}),
		},
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.readRows(`WITH p AS (SELECT c.from_extension_id, c.to_extension_id, c.answered_extension_id, c.outcome, c.talk_ms, c.ring_ms
				FROM calls c WHERE ` + q.callWhere("-") + `),
			r AS (
				SELECT from_extension_id AS ext, 1 AS made, CASE WHEN outcome = 'answered' THEN 1 ELSE 0 END AS made_answered,
					0 AS received, 0 AS answered, talk_ms AS talk, 0 AS ring FROM p WHERE from_extension_id <> ''
				UNION ALL
				SELECT answered_extension_id, 0, 0, 1, 1, CASE WHEN from_extension_id = answered_extension_id THEN 0 ELSE talk_ms END, ring_ms
					FROM p WHERE answered_extension_id <> ''
				UNION ALL
				SELECT to_extension_id, 0, 0, 1, 0, 0, 0 FROM p WHERE to_extension_id <> '' AND to_extension_id <> answered_extension_id
			),
			a AS (SELECT ext, ` + q.sum("received") + ` AS received, ` + q.sum("answered") + ` AS answered, ` + q.sum("made") + ` AS made, ` +
				q.sum("made_answered") + ` AS made_answered, ` + q.sum("talk") + ` AS talk_ms, ` + q.sum("ring") + ` AS ring_ms_sum FROM r GROUP BY ext)
			SELECT ` + q.text("e.id") + ` AS extension_id, e.number AS extension, e.name AS name, COALESCE(d.name, '') AS department,
				COALESCE(a.received, 0) AS received, COALESCE(a.answered, 0) AS answered, COALESCE(a.made, 0) AS made,
				COALESCE(a.made_answered, 0) AS made_answered, COALESCE(a.talk_ms, 0) AS talk_ms, COALESCE(a.ring_ms_sum, 0) AS ring_ms_sum
			FROM extensions e LEFT JOIN a ON a.ext = ` + q.text("e.id") + ` LEFT JOIN departments d ON d.id = e.department_id
			WHERE ` + q.extensionWhere("e"))
			return rows, len(rows), err
		},
		sort: byInternalNumber("extension"),
	})

	var byHour, byWeekday, byPeriod *Definition
	byHour = &Definition{
		ID: "calls_by_hour", Group: "calls",
		Params:  []Param{ParamDepartment, ParamExtension, ParamDirection, ParamTrunk},
		Columns: cols([]Column{keyCol("hour", TypeHour)}, directionColumns(), callColumns()),
		sort:    byNumber("hour"),
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.grouped(q.localInt("c.started_at", "%H"), "hour")
			return rows, len(rows), err
		},
		fill: func(q *query, rows []Row) []Row { return fillNumbers(byHour, rows, "hour", 0, 23) },
	}
	register(byHour)

	byWeekday = &Definition{
		ID: "calls_by_weekday", Group: "calls",
		Params:  []Param{ParamDepartment, ParamExtension, ParamDirection, ParamTrunk},
		Columns: cols([]Column{keyCol("weekday", TypeWeekday)}, directionColumns(), callColumns()),
		sort:    byNumber("weekday"),
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.grouped(q.localInt("c.started_at", "%w"), "weekday")
			for _, r := range rows {
				// Sunday is 0 in the database and 7 in the report (ISO 8601).
				r["weekday"] = (int64(num(r, "weekday"))+6)%7 + 1
			}
			return rows, len(rows), err
		},
		fill: func(q *query, rows []Row) []Row { return fillNumbers(byWeekday, rows, "weekday", 1, 7) },
	}
	register(byWeekday)

	byPeriod = &Definition{
		ID: "calls_by_period", Group: "calls",
		Params:  []Param{ParamDepartment, ParamExtension, ParamDirection, ParamTrunk},
		GroupBy: []string{"day", "week", "month", "hour"},
		Columns: cols([]Column{keyCol("period", TypePeriod)}, directionColumns(), callColumns()),
		sort:    byText("period"),
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.grouped(q.bucket("c.started_at"), "period")
			if err != nil {
				return nil, 0, err
			}
			rows = foldPeriods(byPeriod, q, rows, nil)
			return rows, len(rows), nil
		},
		fill: func(q *query, rows []Row) []Row { return fillPeriods(byPeriod, q, rows) },
	}
	register(byPeriod)

	ringTalk = &Definition{
		ID: "ring_and_talk_times", Group: "calls",
		Params: []Param{ParamDepartment, ParamExtension, ParamTrunk},
		Columns: []Column{
			keyCol("direction", TypeWord), sumCol("answered", TypeCount),
			hiddenSum("ring_ms_sum"),
			derivedCol("ring_ms_avg", TypeDurationMS, deriveAvg("ring_ms_sum", "answered")),
			maxCol("ring_ms_max", TypeDurationMS),
			sumCol("talk_ms", TypeDurationMS),
			derivedCol("talk_ms_avg", TypeDurationMS, deriveAvg("talk_ms", "answered")),
			maxCol("talk_ms_max", TypeDurationMS),
		},
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.readRows(`SELECT c.direction AS direction, ` + q.callMeasures() +
				` FROM calls c WHERE ` + q.callWhere("") + ` GROUP BY c.direction`)
			return rows, len(rows), err
		},
		sort: byDirection,
	}
	ringTalk.fill = fillDirections(&ringTalk)
	register(ringTalk)

	register(&Definition{
		ID: "abandoned_calls", Group: "calls", List: true,
		Params: []Param{ParamDepartment, ParamExtension, ParamDirection, ParamTrunk},
		Columns: []Column{
			keyCol("call_id", TypeText), keyCol("started_at", TypeTime), keyCol("direction", TypeWord),
			keyCol("from_number", TypeNumber), keyCol("from_name", TypeText), keyCol("to_number", TypeNumber),
			keyCol("to_name", TypeText), keyCol("department", TypeText), maxCol("wait_ms", TypeDurationMS),
		},
		rows: func(q *query) ([]Row, int, error) {
			where := q.callWhere("") + " AND " + condAbandoned
			n, err := q.readCount(`SELECT COUNT(*) FROM calls c WHERE ` + where)
			if err != nil {
				return nil, 0, err
			}
			rows, err := q.readRows(`SELECT c.id AS call_id, c.started_at AS started_at, c.direction AS direction, c.from_number AS from_number,
				c.from_name AS from_name, c.to_number AS to_number, c.to_name AS to_name, COALESCE(d.name, '') AS department,
				c.ring_ms AS wait_ms FROM calls c LEFT JOIN departments d ON d.id = c.department_id WHERE ` + where +
				` ORDER BY c.started_at DESC, c.id` + q.page())
			return rows, n, err
		},
		totals: func(q *query) (Row, error) {
			return q.readOne(`SELECT ` + q.max("c.ring_ms") + ` AS wait_ms FROM calls c WHERE ` + q.callWhere("") + " AND " + condAbandoned)
		},
	})

	var activity *Definition
	activity = &Definition{
		ID: "user_activity", Group: "calls",
		Params:  []Param{ParamDepartment, ParamExtension, ParamDirection},
		GroupBy: []string{"day", "week", "month"},
		Columns: []Column{
			keyCol("period", TypePeriod), keyCol("extension_id", TypeText), keyCol("extension", TypeText), keyCol("name", TypeText),
			sumCol("received", TypeCount), sumCol("answered", TypeCount),
			derivedCol("unanswered", TypeCount, func(r Row) any { return int64(num(r, "received") - num(r, "answered")) }),
			sumCol("made", TypeCount), sumCol("talk_ms", TypeDurationMS),
		},
		rows: func(q *query) ([]Row, int, error) {
			rows, err := q.readRows(`WITH p AS (SELECT ` + q.bucket("c.started_at") + ` AS period, c.from_extension_id, c.to_extension_id,
				c.answered_extension_id, c.talk_ms FROM calls c WHERE ` + q.callWhere("-") + `),
			r AS (
				SELECT period, from_extension_id AS ext, 1 AS made, 0 AS received, 0 AS answered, talk_ms AS talk FROM p WHERE from_extension_id <> ''
				UNION ALL
				SELECT period, answered_extension_id, 0, 1, 1, CASE WHEN from_extension_id = answered_extension_id THEN 0 ELSE talk_ms END
					FROM p WHERE answered_extension_id <> ''
				UNION ALL
				SELECT period, to_extension_id, 0, 1, 0, 0 FROM p WHERE to_extension_id <> '' AND to_extension_id <> answered_extension_id
			),
			a AS (SELECT period, ext, ` + q.sum("received") + ` AS received, ` + q.sum("answered") + ` AS answered, ` +
				q.sum("made") + ` AS made, ` + q.sum("talk") + ` AS talk_ms FROM r GROUP BY period, ext)
			SELECT a.period AS period, ` + q.text("e.id") + ` AS extension_id, e.number AS extension, e.name AS name,
				a.received AS received, a.answered AS answered, a.made AS made, a.talk_ms AS talk_ms
			FROM a JOIN extensions e ON ` + q.text("e.id") + ` = a.ext WHERE ` + q.extensionWhere("e"))
			if err != nil {
				return nil, 0, err
			}
			rows = foldPeriods(activity, q, rows, []string{"extension_id"})
			return rows, len(rows), nil
		},
		sort: func(a, b Row) bool {
			if x, y := str(a, "period"), str(b, "period"); x != y {
				return x < y
			}
			return numberLess(str(a, "extension"), str(b, "extension"))
		},
	}
	register(activity)
}

// extensionWhere scopes a report by the department of the extension in
// table alias e, with the department and extension filters.
func (q *query) extensionWhere(e string) string {
	w := []string{q.inScope(e + ".department_id")}
	if q.p.Department != 0 {
		w = append(w, e+".department_id = "+id(q.p.Department))
	}
	if q.p.Extension != 0 {
		w = append(w, e+".id = "+id(q.p.Extension))
	}
	return strings.Join(w, " AND ")
}

// readOne reads a query of one row, nil for none.
func (q *query) readOne(sqlText string) (Row, error) {
	rows, err := q.readRows(sqlText)
	if err != nil || len(rows) == 0 {
		return nil, err
	}
	return rows[0], nil
}

// fillNumbers adds a zero row for every number from lo to hi a report
// lacks.
func fillNumbers(def *Definition, rows []Row, key string, lo, hi int64) []Row {
	have := map[int64]bool{}
	for _, r := range rows {
		have[int64(num(r, key))] = true
	}
	for n := lo; n <= hi; n++ {
		if !have[n] {
			rows = append(rows, zeroRow(def, Row{key: n}))
		}
	}
	return rows
}

// numberLess orders internal numbers by length, then as text, so 99 comes
// before 100.
func numberLess(a, b string) bool {
	if len(a) != len(b) {
		return len(a) < len(b)
	}
	return a < b
}
