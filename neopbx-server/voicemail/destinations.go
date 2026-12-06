package voicemail

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The store knows a box and the dial-in menu as destinations: DIDs,
// inbound rules, a trunk's default and later forwarding rules point at
// them. A box's operator is a destination too, cleared when it goes.
func init() {
	calling.RegisterDestinationKind(calling.DestinationKind{Name: KindVoicemail, Department: func(ctx context.Context, q store.Querier, id int64) (int64, error) {
		var dept int64
		err := q.QueryRow(ctx, `SELECT department_id FROM voicemail_boxes WHERE id = ? AND (extension_id IS NOT NULL OR kind = 'shared')`, id).Scan(&dept)
		if isNoRows(err) {
			return 0, calling.ErrDestinationInvalid
		}
		return dept, err
	}})
	calling.RegisterDestinationKind(calling.DestinationKind{Name: KindMenu, Department: func(ctx context.Context, q store.Querier, id int64) (int64, error) {
		var dept int64
		err := q.QueryRow(ctx, `SELECT id FROM departments WHERE id = ?`, id).Scan(&dept)
		if isNoRows(err) {
			return 0, calling.ErrDestinationInvalid
		}
		return dept, err
	}})
	calling.RegisterDestinationColumns(calling.DestinationColumns{Table: "voicemail_boxes", KindColumn: "operator_kind", IDColumn: "operator_id",
		OnRelease: calling.ReleaseClear})
}
