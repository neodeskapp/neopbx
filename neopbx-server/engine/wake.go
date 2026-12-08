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
	delete(c.declinedWake, device.ID)
	c.wakeDevices[device.ID] = device
	return true
}

// OfferSilentWake offers a wake to a device that rings over SIP but has not
// been heard from lately, so a frozen phone app still gets the call (#868).
func (c *Call) OfferSilentWake(device Device) bool {
	return c.e.cfg.Silent != nil && c.e.cfg.Silent(device.ID) && c.OfferWake(device)
}

// DeclineWake ends wakes for extensionID after one of its devices declined the
// call, marking those devices declined so they stop without a missed call.
func (c *Call) DeclineWake(extensionID string) {
	if extensionID == "" || len(c.wakeDevices) == 0 {
		return
	}
	changed := false
	var stopped []string
	for id, dev := range c.wakeDevices {
		if dev.ExtensionID == extensionID {
			delete(c.wakeDevices, id)
			if c.declinedWake == nil {
				c.declinedWake = make(map[string]bool)
			}
			c.declinedWake[id] = true
			stopped = append(stopped, id)
			changed = true
		}
	}
	c.abortPendingAnswersFor(stopped, true)
	if changed {
		c.publish(LiveCallChanged)
	}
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
	c.abortPendingAnswersFor(ids, false)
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

func (c *Call) declinedWakeSnapshot() []string {
	if len(c.declinedWake) == 0 {
		return nil
	}
	ids := make([]string, 0, len(c.declinedWake))
	for id := range c.declinedWake {
		ids = append(ids, id)
	}
	sort.Strings(ids)
	return ids
}
