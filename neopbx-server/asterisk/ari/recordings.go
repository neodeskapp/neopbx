package ari

import (
	"context"
	"encoding/json"
	"io"
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// MaxStoredRecording is the largest stored recording StoredRecording
// reads: an hour of 8 kHz 16-bit audio is about 58 MB.
const MaxStoredRecording = 64 << 20

// StoredRecording reads the file of a finished recording from Asterisk's
// recording folder (GET /recordings/stored/{name}/file). The server reads
// it over ARI and not from the folder, so the spool folder's rights do
// not matter and the server needs no write access there.
func (c *Client) StoredRecording(ctx context.Context, name string) ([]byte, error) {
	const op = "read stored recording"
	if name == "" {
		return nil, asterisk.NewError(op, asterisk.ErrInvalid, "a name is required")
	}
	if _, ok := ctx.Deadline(); !ok {
		var cancel context.CancelFunc
		ctx, cancel = context.WithTimeout(ctx, c.cfg.RequestTimeout)
		defer cancel()
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, c.base.String()+"/recordings/stored/"+seg(name)+"/file", nil)
	if err != nil {
		return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrInvalid, Err: err}
	}
	req.Header.Set("Authorization", basicAuth(c.cfg.Username, c.cfg.Password))
	resp, err := c.http.Do(req)
	if err != nil {
		return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrUnavailable, Err: err}
	}
	defer resp.Body.Close()
	data, err := io.ReadAll(io.LimitReader(resp.Body, MaxStoredRecording+1))
	if err != nil {
		return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrUnavailable, Err: err}
	}
	if resp.StatusCode >= 200 && resp.StatusCode < 300 {
		if len(data) > MaxStoredRecording {
			return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrFailed, Status: resp.StatusCode, Message: "the recording is too large"}
		}
		return data, nil
	}
	var msg struct {
		Message string `json:"message"`
		Error   string `json:"error"`
	}
	_ = json.Unmarshal(data, &msg)
	m := msg.Message
	if m == "" {
		m = msg.Error
	}
	return nil, &asterisk.Error{Op: op, Kind: kindFor(resp.StatusCode, m, nil), Status: resp.StatusCode, Message: m}
}

// DeleteStoredRecording removes a finished recording from Asterisk's
// recording folder (DELETE /recordings/stored/{name}).
func (c *Client) DeleteStoredRecording(ctx context.Context, name string) error {
	if name == "" {
		return asterisk.NewError("delete stored recording", asterisk.ErrInvalid, "a name is required")
	}
	return c.do(ctx, "delete stored recording", http.MethodDelete, "recordings/stored/"+seg(name), nil, nil, nil, nil)
}
