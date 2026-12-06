package reports

import (
	"strings"
)

// agentKeys are the key columns of a report per queue and agent.
func agentKeys() []Column {
	return []Column{keyCol("queue_id", TypeText), keyCol("queue", TypeText), keyCol("queue_name", TypeText),
		keyCol("extension_id", TypeText), keyCol("extension", TypeText), keyCol("name", TypeText)}
}

func byQueueAndAgent(a, b Row) bool {
	if x, y := str(a, "queue"), str(b, "queue"); x != y {
		return numberLess(x, y)
	}
	return numberLess(str(a, "extension"), str(b, "extension"))
}

// AgentStates are the states queue_agent_states records, in the order of
// the report's columns.
var AgentStates = []string{"available", "ringing", "busy", "wrap_up", "on_break"}

func init() {
	register(&Definition{
		ID: "agent_performance", Group: "agents",
		Params: []Param{ParamDepartment, ParamQueue, ParamExtension},
		Columns: cols(agentKeys(), []Column{
			sumCol("offered", TypeCount), sumCol("answered", TypeCount),
			derivedCol("missed", TypeCount, func(r Row) any { return int64(max(0, num(r, "offered")-num(r, "answered"))) }),
			derivedCol("answered_percent", TypePercent, derivePercent("answered", "offered")),
			sumCol("talk_ms", TypeDurationMS),
			derivedCol("talk_ms_avg", TypeDurationMS, deriveAvg("talk_ms", "answered")),
		}),
		rows: func(q *query) ([]Row, int, error) {
			agent := ""
			if q.p.Extension != 0 {
				agent = " WHERE extension_id = " + idText(q.p.Extension)
			}
			rows, err := q.readRows(q.queueVisits() + `,
				offers AS (SELECT DISTINCT v.queue_id AS queue_id, v.call_id AS call_id, l.extension_id AS extension_id FROM v
					JOIN call_legs l ON l.call_id = v.call_id AND l.role = 'callee' AND l.extension_id <> ''
					AND l.started_at >= v.entered_at AND l.started_at <= v.left_at),
				x AS (SELECT queue_id, extension_id, 1 AS offered, 0 AS answered, 0 AS talk FROM offers
					UNION ALL
					SELECT queue_id, agent, 0, 1, talk_ms FROM va WHERE answered = 1 AND agent <> ''),
				a AS (SELECT queue_id, extension_id, ` + q.sum("offered") + ` AS offered, ` + q.sum("answered") + ` AS answered,
					` + q.sum("talk") + ` AS talk_ms FROM x` + agent + ` GROUP BY queue_id, extension_id)
				SELECT a.queue_id AS queue_id, qu.number AS queue, qu.name AS queue_name, a.extension_id AS extension_id,
					COALESCE(e.number, '') AS extension, COALESCE(e.name, '') AS name,
					CASE WHEN a.offered < a.answered THEN a.answered ELSE a.offered END AS offered, a.answered AS answered, a.talk_ms AS talk_ms
				FROM a JOIN queues qu ON ` + q.text("qu.id") + ` = a.queue_id LEFT JOIN extensions e ON ` + q.text("e.id") + ` = a.extension_id
				WHERE ` + q.queueWhere("qu"))
			return rows, len(rows), err
		},
		sort: byQueueAndAgent,
	})

	stateCols := []Column{derivedCol("logged_in_ms", TypeDurationMS, func(r Row) any {
		var s float64
		for _, st := range AgentStates {
			s += num(r, st+"_ms")
		}
		return int64(s)
	})}
	for _, st := range AgentStates {
		stateCols = append(stateCols, sumCol(st+"_ms", TypeDurationMS))
	}
	register(&Definition{
		ID: "agent_states", Group: "agents",
		Params:  []Param{ParamDepartment, ParamQueue, ParamExtension},
		Columns: cols(agentKeys(), stateCols),
		rows: func(q *query) ([]Row, int, error) {
			end := q.least("COALESCE(st.ended_at, "+q.ts(q.now)+")", q.to())
			begin := q.greatest("st.started_at", q.from())
			where := []string{"st.started_at < " + q.to(), "(st.ended_at IS NULL OR st.ended_at > " + q.from() + ")",
				"st.started_at < " + q.ts(q.now), q.queueWhere("qu")}
			if q.p.Extension != 0 {
				where = append(where, "st.extension_id = "+id(q.p.Extension))
			}
			raw, err := q.readRows(`SELECT ` + q.text("st.queue_id") + ` AS queue_id, ` + q.text("st.extension_id") + ` AS extension_id,
				st.state AS state, ` + q.sum(q.ms(begin, end)) + ` AS ms
				FROM queue_agent_states st JOIN queues qu ON qu.id = st.queue_id
				WHERE ` + strings.Join(where, " AND ") + ` GROUP BY st.queue_id, st.extension_id, st.state`)
			if err != nil {
				return nil, 0, err
			}
			names, err := q.readRows(`SELECT ` + q.text("qu.id") + ` AS queue_id, qu.number AS queue, qu.name AS queue_name FROM queues qu`)
			if err != nil {
				return nil, 0, err
			}
			exts, err := q.readRows(`SELECT ` + q.text("e.id") + ` AS extension_id, e.number AS extension, e.name AS name FROM extensions e`)
			if err != nil {
				return nil, 0, err
			}
			queueByID, extByID := map[string]Row{}, map[string]Row{}
			for _, r := range names {
				queueByID[str(r, "queue_id")] = r
			}
			for _, r := range exts {
				extByID[str(r, "extension_id")] = r
			}
			byKey := map[string]Row{}
			var out []Row
			for _, r := range raw {
				k := str(r, "queue_id") + "/" + str(r, "extension_id")
				row := byKey[k]
				if row == nil {
					qn, en := queueByID[str(r, "queue_id")], extByID[str(r, "extension_id")]
					row = Row{"queue_id": str(r, "queue_id"), "queue": str(qn, "queue"), "queue_name": str(qn, "queue_name"),
						"extension_id": str(r, "extension_id"), "extension": str(en, "extension"), "name": str(en, "name")}
					for _, st := range AgentStates {
						row[st+"_ms"] = int64(0)
					}
					byKey[k] = row
					out = append(out, row)
				}
				if st := str(r, "state"); contains(AgentStates, st) {
					row[st+"_ms"] = int64(num(row, st+"_ms") + num(r, "ms"))
				}
			}
			return out, len(out), nil
		},
		sort: byQueueAndAgent,
	})

	register(&Definition{
		ID: "agent_logins", Group: "agents", List: true,
		Params: []Param{ParamDepartment, ParamQueue, ParamExtension},
		Columns: []Column{
			keyCol("at", TypeTime), keyCol("action", TypeWord), keyCol("extension", TypeText), keyCol("name", TypeText),
			keyCol("queue", TypeText), keyCol("queue_name", TypeText), keyCol("reason", TypeWord), keyCol("actor", TypeText),
		},
		rows: func(q *query) ([]Row, int, error) {
			inner := `SELECT a.id AS entry_id, a.at AS at, SUBSTR(a.action, 7) AS action,
				CASE WHEN a.action LIKE 'queue.break%' THEN a.target_id ELSE COALESCE(` + q.json("a.details", "extension_id") + `, '') END AS ext,
				CASE WHEN a.action LIKE 'queue.agent%' THEN a.target_id ELSE '' END AS queue_ref,
				COALESCE(` + q.json("a.details", "reason") + `, '') AS reason, a.actor_name AS actor_name, a.department_id AS department_id
				FROM audit_log a WHERE a.action IN ('queue.agent_logged_in', 'queue.agent_logged_out', 'queue.break_started', 'queue.break_ended')
				AND ` + q.period("a.at") + ` AND ` + q.inScope("a.department_id")
			if q.p.Department != 0 {
				inner += " AND a.department_id = " + id(q.p.Department)
			}
			where := []string{"1=1"}
			if q.p.Queue != 0 {
				where = append(where, "x.queue_ref = "+idText(q.p.Queue))
			}
			if q.p.Extension != 0 {
				where = append(where, "x.ext = "+idText(q.p.Extension))
			}
			from := ` FROM (` + inner + `) x LEFT JOIN extensions e ON ` + q.text("e.id") + ` = x.ext
				LEFT JOIN queues qu ON ` + q.text("qu.id") + ` = x.queue_ref WHERE ` + strings.Join(where, " AND ")
			n, err := q.readCount(`SELECT COUNT(*)` + from)
			if err != nil {
				return nil, 0, err
			}
			rows, err := q.readRows(`SELECT x.at AS at, x.action AS action, COALESCE(e.number, '') AS extension, COALESCE(e.name, '') AS name,
				COALESCE(qu.number, '') AS queue, COALESCE(qu.name, '') AS queue_name, x.reason AS reason, x.actor_name AS actor` + from +
				` ORDER BY x.at DESC, x.entry_id DESC` + q.page())
			return rows, n, err
		},
	})
}
