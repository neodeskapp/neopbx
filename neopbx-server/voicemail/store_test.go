package voicemail

import (
	"context"
	"fmt"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// TestBoxesAreMadeInTheOrderOfTheExtensions: the boxes EnsureBoxes makes
// get their ids in the order of the extensions' ids, on both databases,
// also after the extensions were changed (PostgreSQL then reads the
// changed rows last). The sample data and the contract goldens rely on it.
func TestBoxesAreMadeInTheOrderOfTheExtensions(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		ctx := context.Background()
		if _, err := db.Migrate(ctx); err != nil {
			t.Fatal(err)
		}
		now := store.TimeValue(start)
		var ids []int64
		for i := 0; i < 6; i++ {
			id, err := db.Insert(ctx, `INSERT INTO extensions (number, department_id, name, created_at, updated_at) VALUES (?, 1, ?, ?, ?)`,
				fmt.Sprintf("2%02d", i), fmt.Sprintf("Person %d", i), now, now)
			if err != nil {
				t.Fatal(err)
			}
			ids = append(ids, id)
		}
		// Change the first extensions, so their rows move to the end of the
		// table in PostgreSQL.
		for _, id := range ids[:3] {
			if _, err := db.Exec(ctx, `UPDATE extensions SET name = name || ' changed' WHERE id = ?`, id); err != nil {
				t.Fatal(err)
			}
		}
		if _, err := EnsureBoxes(ctx, db, "notify", start); err != nil {
			t.Fatal(err)
		}
		rows, err := db.Query(ctx, `SELECT extension_id FROM voicemail_boxes ORDER BY id`)
		if err != nil {
			t.Fatal(err)
		}
		defer rows.Close()
		var got []int64
		for rows.Next() {
			var ext int64
			if err := rows.Scan(&ext); err != nil {
				t.Fatal(err)
			}
			got = append(got, ext)
		}
		if fmt.Sprint(got) != fmt.Sprint(ids) {
			t.Fatalf("boxes in the order of extensions %v, want %v", got, ids)
		}
	})
}
