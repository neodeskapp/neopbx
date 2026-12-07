package engine

import "sort"

// OfferWake keeps a sleeping device eligible to answer until its ring
// attempt ends. The callback reads a snapshot and never sends a push here.
func (c *Call) OfferWake(device Device) bool {
	if c.e.cfg.Wakeable == nil || device.ExtensionID == c.rec.From.ExtensionID || !c.e.cfg.Wakeable(device.ID) {
		return false
	}
	if c.wakeDevices == nil {
		c.wakeDevices = make(map[string]Device)
	}
	c.wakeDevices[device.ID] = device
	return true
}

// EndWake removes these devices from this ring attempt.
func (c *Call) EndWake(ids []string) {
	changed := false
	for _, id := range ids {
		if _, ok := c.wakeDevices[id]; ok {
			delete(c.wakeDevices, id)
			changed = true
		}
	}
	if changed {
		c.publish(LiveCallChanged)
	}
}

func (c *Call) clearWake() {
	if len(c.wakeDevices) != 0 {
		clear(c.wakeDevices)
		c.publish(LiveCallChanged)
	}
}

func (c *Call) wakeSnapshot() []string {
	if len(c.wakeDevices) == 0 {
		return nil
	}
	ids := make([]string, 0, len(c.wakeDevices))
	for id := range c.wakeDevices {
		ids = append(ids, id)
	}
	sort.Strings(ids)
	return ids
}
