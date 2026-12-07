package widget

import (
	"context"
	"sync"
)

// MemoryInbox is an Inbox in memory, for tests: it keeps what it got and
// numbers conversations from 1.
type MemoryInbox struct {
	mu         sync.Mutex
	Deliveries []Delivery
	EndedIDs   []int64
	next       int64
	// Err, when set, is answered by Deliver.
	Err error
}

// Deliver keeps the delivery and answers its conversation.
func (m *MemoryInbox) Deliver(_ context.Context, d Delivery) (int64, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.Err != nil {
		return 0, m.Err
	}
	if d.ConversationID == 0 {
		m.next++
		d.ConversationID = m.next
	}
	m.Deliveries = append(m.Deliveries, d)
	return d.ConversationID, nil
}

// Ended keeps the conversation that ended.
func (m *MemoryInbox) Ended(_ context.Context, conversationID, _ int64) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.EndedIDs = append(m.EndedIDs, conversationID)
	return nil
}

// All returns a copy of the deliveries.
func (m *MemoryInbox) All() []Delivery {
	m.mu.Lock()
	defer m.mu.Unlock()
	return append([]Delivery(nil), m.Deliveries...)
}
