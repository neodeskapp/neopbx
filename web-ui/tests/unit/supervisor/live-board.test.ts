import { describe, expect, test } from 'vitest';
import type { SupervisorLiveBoard, SupervisorLiveCall } from '#lib/api/supervisor.ts';
import {
	activeCallsForBoard,
	agentAvailability,
	agentPresenceKind,
	applyBoardEvent,
	boardWaitingCount,
	filterActiveCalls,
	filterBoardAgents,
	formatTimer,
	isLiveBoardEvent,
	isQueueAgentFree,
	longestWaitSeconds,
	partyLabel,
	partyNumber,
	shouldRefreshBoard,
	transferTargets
} from '#lib/supervisor/live-board.ts';

function emptyBoard(): SupervisorLiveBoard {
	return {
		live: true,
		own_extension: { extension_id: '10', number: '200', name: 'Clara Fernhill' },
		own_agent: null,
		sections: { calls: true, queues: true, ring_groups: true, agents: true, parking: true, wallboards: true },
		may_edit_parking: true,
		calls: [],
		waiting: [],
		parked: [],
		park_slots: [
			{ id: '1', number: '70', name: 'Front desk', department_id: '1', capacity: 1, may_retrieve: true }
		],
		queues: [
			{
				id: '7',
				number: '700',
				name: 'Support line',
				department_id: '1',
				sla_seconds: 30,
				supervised: false,
				may_change_agents: true,
				may_listen: true,
				may_edit_supervisors: true,
				waiting: 0,
				longest_waiting_since: null,
				answered: 0,
				abandoned: 0,
				service_level_percent: null,
				free_agents: 1,
				total_agents: 2,
				callers: [],
				agents: []
			}
		],
		ring_groups: [],
		agents: [
			{
				extension_id: '11',
				number: '201',
				name: 'Jonas Weber',
				department_id: '1',
				department_name: 'Support',
				status: 'available',
				status_message: '',
				line: 'idle',
				devices_online: 1,
				calls: [],
				queues: [
					{
						queue_id: '7',
						logged_in: true,
						on_break: false,
						state: 'available',
						answered: 2,
						may_change: true
					}
				],
				may_open_status: true
			},
			{
				extension_id: '12',
				number: '202',
				name: 'Lea Brandt',
				department_id: '1',
				department_name: 'Support',
				status: 'available',
				status_message: '',
				line: 'idle',
				devices_online: 1,
				calls: [],
				queues: [
					{ queue_id: '7', logged_in: true, on_break: true, state: 'on_break', answered: 1, may_change: true }
				],
				may_open_status: true
			},
			{
				extension_id: '13',
				number: '301',
				name: 'Ben Schulz',
				department_id: '2',
				department_name: 'Sales',
				status: 'available',
				status_message: '',
				line: 'on_call',
				devices_online: 1,
				calls: [],
				queues: [],
				may_open_status: false
			}
		],
		sessions: [],
		at: '2026-12-08T10:00:00.000Z'
	};
}

function sampleCall(overrides: Partial<SupervisorLiveCall> = {}): SupervisorLiveCall {
	return {
		id: 'c1',
		state: 'ringing',
		direction: 'inbound',
		department_id: '1',
		trunk_id: '1',
		trunk_name: 'Carrier',
		emergency: false,
		on_hold: false,
		from: {
			extension_id: '',
			extension: '',
			name: 'Brandt Logistics',
			device_id: '',
			number: '+49301234',
			trunk_id: '1'
		},
		to: { extension_id: '', extension: '', name: 'Support line', device_id: '', number: '700', trunk_id: '' },
		answered_by: null,
		ringing_device_ids: [],
		started_at: '2026-12-08T09:59:00.000Z',
		answered_at: null,
		ended_at: null,
		outcome: '',
		ended_by: '',
		parties: [],
		held_by: null,
		queue: null,
		recording: false,
		may_control: true,
		may_listen: false,
		may_park: false,
		...overrides
	};
}

describe('live-board helpers', () => {
	test('formatTimer renders MM:SS and H:MM:SS', () => {
		expect(formatTimer(-4)).toBe('00:00');
		expect(formatTimer(8)).toBe('00:08');
		expect(formatTimer(102)).toBe('01:42');
		expect(formatTimer(3665)).toBe('1:01:05');
	});

	test('applyBoardEvent tracks a call from ringing in queue to talking to ended in-place', () => {
		let b = emptyBoard();
		const ringing = sampleCall();
		b = applyBoardEvent(b, { type: 'call.ringing', call: ringing }, { canControl: true, canListen: true });
		expect(b.waiting).toHaveLength(1);
		expect(b.waiting[0]!.queue?.name).toBe('Support line');
		expect(activeCallsForBoard(b.calls, b.waiting)).toHaveLength(0);

		const answered = sampleCall({
			state: 'talking',
			answered_at: '2026-12-08T09:59:20.000Z',
			answered_by: {
				extension_id: '11',
				extension: '201',
				name: 'Jonas Weber',
				device_id: 'd1',
				number: '201',
				trunk_id: ''
			},
			parties: [
				ringing.from,
				{
					extension_id: '11',
					extension: '201',
					name: 'Jonas Weber',
					device_id: 'd1',
					number: '201',
					trunk_id: ''
				}
			]
		});
		b = applyBoardEvent(b, { type: 'call.answered', call: answered }, { canControl: true, canListen: true });
		expect(b.waiting).toHaveLength(0);
		expect(activeCallsForBoard(b.calls, b.waiting)).toHaveLength(1);
		expect(b.calls[0]!.may_listen).toBe(true);

		b = applyBoardEvent(
			b,
			{ type: 'call.ended', call: { ...answered, state: 'ended' } },
			{ canControl: true, canListen: true }
		);
		expect(b.calls).toHaveLength(0);
		expect(b.waiting).toHaveLength(0);
	});

	test('applyBoardEvent updates presence, status and pbx link in-place', () => {
		let b = emptyBoard();
		b = applyBoardEvent(
			b,
			{ type: 'extension.presence', extension: { id: '11', state: 'on_call', registered_devices: 2 } },
			{ canControl: true, canListen: true }
		);
		expect(b.agents[0]!.line).toBe('on_call');
		expect(b.agents[0]!.devices_online).toBe(2);

		b = applyBoardEvent(
			b,
			{ type: 'extension.status', status: { extension_id: '11', status: 'dnd', message: 'In meeting' } },
			{ canControl: true, canListen: true }
		);
		expect(b.agents[0]!.status).toBe('dnd');
		expect(b.agents[0]!.status_message).toBe('In meeting');

		b = applyBoardEvent(
			b,
			{ type: 'pbx.link', link: { connected: false } },
			{ canControl: true, canListen: true }
		);
		expect(b.live).toBe(false);
	});

	test('event classification keeps call bursts off refresh loops', () => {
		expect(isLiveBoardEvent({ type: 'call.started' })).toBe(true);
		expect(isLiveBoardEvent({ type: 'parking.changed' })).toBe(true);
		expect(isLiveBoardEvent({ type: 'extension.status' })).toBe(true);
		expect(isLiveBoardEvent({ type: 'chat.message' })).toBe(false);

		expect(shouldRefreshBoard({ type: 'call.started' })).toBe(false);
		expect(shouldRefreshBoard({ type: 'call.ringing' })).toBe(false);
		expect(shouldRefreshBoard({ type: 'queue.changed' })).toBe(true);
		expect(shouldRefreshBoard({ type: 'parking.changed' })).toBe(true);
	});

	test('filtering, presence, availability and transfer ordering', () => {
		const b = emptyBoard();
		expect(agentPresenceKind(b.agents[0]!, '7')).toBe('available');
		expect(agentPresenceKind(b.agents[1]!, '7')).toBe('away');
		expect(agentPresenceKind(b.agents[2]!, 'all')).toBe('on-call');

		expect(agentAvailability(b.agents, b.queues, '7')).toEqual({ free: 1, total: 2 });
		// Non-queue extensions (301) are excluded when queues exist so ribbon and queue cards agree
		expect(agentAvailability(b.agents, b.queues, 'all')).toEqual({ free: 1, total: 2 });
		expect(isQueueAgentFree(b.agents[0]!, 'all')).toBe(true);
		expect(isQueueAgentFree(b.agents[1]!, 'all')).toBe(false);
		expect(
			isQueueAgentFree(
				{
					...b.agents[0]!,
					queues: [
						{ queue_id: '7', logged_in: false, on_break: false, state: null, answered: 0, may_change: true }
					]
				},
				'all'
			)
		).toBe(false);

		// Internal ringing call stays in Active calls (up now) and never inflates Waiting in queue
		const internalRinging = sampleCall({
			id: 'c-ring-internal',
			direction: 'internal',
			from: {
				extension_id: '11',
				extension: '201',
				name: 'Jonas Weber',
				device_id: 'd1',
				number: '201',
				trunk_id: ''
			},
			to: {
				extension_id: '12',
				extension: '202',
				name: 'Lea Brandt',
				device_id: 'd2',
				number: '202',
				trunk_id: ''
			}
		});
		const afterRing = applyBoardEvent(
			b,
			{ type: 'call.ringing', call: internalRinging },
			{ canControl: true, canListen: true }
		);
		expect(afterRing.waiting).toHaveLength(0);
		expect(boardWaitingCount(afterRing.queues)).toBe(0);
		expect(activeCallsForBoard(afterRing.calls, afterRing.waiting).map((c) => c.id)).toEqual([
			'c-ring-internal'
		]);

		expect(partyLabel({ name: '', number: '+493023125992' })).toBe('+49 30 23125 992');
		expect(partyNumber({ number: '+493023125992' })).toBe('+49 30 23125 992');

		expect(filterBoardAgents(b.agents, '7', '').map((a) => a.number)).toEqual(['201', '202']);
		expect(filterBoardAgents(b.agents, 'all', 'ben').map((a) => a.number)).toEqual(['301']);

		// Transfer targets place available extensions first and exclude active parties
		expect(transferTargets(b.agents, ['13'], '').map((a) => a.number)).toEqual(['201', '202']);
		expect(transferTargets(b.agents, [], '').map((a) => a.number)).toEqual(['201', '202', '301']);

		const calls = [
			sampleCall({ id: 'c1', state: 'talking' }),
			sampleCall({ id: 'c2', state: 'talking', trunk_name: 'SIPgate' })
		];
		expect(filterActiveCalls(calls, 'sipgate').map((c) => c.id)).toEqual(['c2']);

		const now = Date.parse('2026-12-08T10:00:30.000Z');
		expect(
			longestWaitSeconds(
				[
					{
						call_id: 'w1',
						kind: 'queue',
						from: { extension_id: '', number: '1', name: '' },
						to: { extension_id: '', number: '700', name: '' },
						queue: null,
						department_id: '1',
						since: '2026-12-08T09:59:00.000Z',
						may_divert: true
					}
				],
				b.queues,
				now
			)
		).toBe(90);
	});
});
