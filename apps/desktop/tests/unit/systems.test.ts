import { describe, expect, it } from 'vitest';
import {
	activeSystem,
	addSystem,
	buildSystemsSnapshot,
	LEGACY_PARTITION,
	LEGACY_SYSTEM_ID,
	moveSystem,
	partitionForSystem,
	removeSystem,
	renameSystem,
	reorderSystem,
	validateSystemName,
	windowTitle,
	type PhoneSystem,
	type SystemRuntimeInfo
} from '../../src/systems.ts';

describe('the phone systems model', () => {
	it('adds systems with distinct partitions and rejects duplicate origins', () => {
		const a = addSystem([], { origin: 'https://pbx.example.com', name: 'Fernhill IT' }, () => 'aabbccddeeff');
		expect(a.ok).toBe(true);
		if (!a.ok) return;
		expect(a.system).toEqual({
			id: 'sys_aabbccddeeff',
			name: 'Fernhill IT',
			origin: 'https://pbx.example.com',
			partition: 'persist:neopbx-sys_aabbccddeeff'
		});

		const dup = addSystem(a.systems, { origin: 'https://pbx.example.com/phone' });
		expect(dup).toEqual({ ok: false, error: 'duplicate' });

		const b = addSystem(a.systems, { origin: 'https://pbx.example.org' }, () => '112233445566');
		expect(b.ok).toBe(true);
		if (!b.ok) return;
		expect(b.system.name).toBe('pbx.example.org');
		expect(b.system.partition).not.toBe(a.system.partition);
		expect(b.systems).toHaveLength(2);
	});

	it('keeps the original partition for the migrated default system', () => {
		expect(partitionForSystem(LEGACY_SYSTEM_ID)).toBe(LEGACY_PARTITION);
		expect(partitionForSystem('sys_1234')).toBe('persist:neopbx-sys_1234');
	});

	it('renames, reorders and removes systems while updating active and default ids', () => {
		const list: PhoneSystem[] = [
			{ id: 's1', name: 'Fernhill IT', origin: 'https://one.example.com', partition: 'persist:neopbx-s1' },
			{ id: 's2', name: 'Branch', origin: 'https://two.example.com', partition: 'persist:neopbx-s2' },
			{ id: 's3', name: 'Support', origin: 'https://three.example.com', partition: 'persist:neopbx-s3' }
		];

		const renamed = renameSystem(list, 's2', '  Hamburg office  ');
		expect(renamed.ok).toBe(true);
		if (!renamed.ok) return;
		expect(renamed.systems[1]?.name).toBe('Hamburg office');
		expect(renameSystem(list, 's2', '')).toEqual({ ok: false, error: 'invalid_name' });
		expect(renameSystem(list, 's2', 'Bad\nName')).toEqual({ ok: false, error: 'invalid_name' });
		expect(renameSystem(list, 'missing', 'Valid')).toEqual({ ok: false, error: 'not_found' });

		const moved = moveSystem(renamed.systems, 's3', -1);
		expect(moved?.map((s) => s.id)).toEqual(['s1', 's3', 's2']);
		const reordered = reorderSystem(moved!, 's2', 0);
		expect(reordered?.map((s) => s.id)).toEqual(['s2', 's1', 's3']);

		const removed = removeSystem(reordered!, 's2', 's2', 's2');
		expect(removed.removed?.id).toBe('s2');
		expect(removed.systems.map((s) => s.id)).toEqual(['s1', 's3']);
		expect(removed.activeSystemId).toBe('s1');
		expect(removed.defaultLinkSystemId).toBe('');
		expect(activeSystem(removed.systems, 'unknown')?.id).toBe('s1');
	});

	it('strips origins and partitions from the bridge snapshot', () => {
		const list: PhoneSystem[] = [
			{ id: 's1', name: 'Fernhill IT', origin: 'https://one.example.com', partition: 'persist:neopbx-s1' },
			{ id: 's2', name: 'Branch', origin: 'https://two.example.org', partition: 'persist:neopbx-s2' }
		];
		const runtime = new Map<string, SystemRuntimeInfo>([
			['s1', { status: 'ready', inCall: false, ringingCount: 0, unreadCount: 0 }],
			['s2', { status: 'ringing', inCall: false, ringingCount: 1, unreadCount: 3 }]
		]);
		const snap = buildSystemsSnapshot(list, 's1', runtime);
		expect(snap.activeId).toBe('s1');
		expect(snap.systems).toEqual([
			{
				id: 's1',
				name: 'Fernhill IT',
				active: true,
				status: 'ready',
				in_call: false,
				ringing_count: 0,
				unread_count: 0
			},
			{
				id: 's2',
				name: 'Branch',
				active: false,
				status: 'ringing',
				in_call: false,
				ringing_count: 1,
				unread_count: 3
			}
		]);
		const serialized = JSON.stringify(snap);
		expect(serialized).not.toContain('example.com');
		expect(serialized).not.toContain('example.org');
		expect(serialized).not.toContain('persist:');
	});

	it('names which system a ringing or live call is on in the window title', () => {
		const list: PhoneSystem[] = [
			{ id: 's1', name: 'Fernhill IT', origin: 'https://one.example.com', partition: 'persist:neopbx-s1' },
			{ id: 's2', name: 'Branch', origin: 'https://two.example.org', partition: 'persist:neopbx-s2' }
		];
		const texts = {
			incomingOn: (system: string) => `Incoming call on ${system}`,
			inCallOn: (system: string) => `In a call on ${system}`
		};
		expect(windowTitle([], '', new Map(), texts)).toBe('NeoPBX');
		expect(windowTitle(list, 's1', new Map(), texts)).toBe('Fernhill IT - NeoPBX');

		const bgRinging = new Map<string, SystemRuntimeInfo>([
			['s1', { status: 'in_call', inCall: true, ringingCount: 0 }],
			['s2', { status: 'ringing', inCall: false, ringingCount: 1 }]
		]);
		expect(windowTitle(list, 's1', bgRinging, texts)).toBe('Incoming call on Branch - Fernhill IT - NeoPBX');

		const activeCall = new Map<string, SystemRuntimeInfo>([
			['s1', { status: 'in_call', inCall: true, ringingCount: 0 }]
		]);
		expect(windowTitle(list, 's1', activeCall, texts)).toBe('In a call on Fernhill IT - NeoPBX');
	});

	it('rejects control characters and overlong system names', () => {
		expect(validateSystemName('x'.repeat(61))).toBeNull();
		expect(validateSystemName('x'.repeat(60))).toBe('x'.repeat(60));
		expect(validateSystemName('a\tb')).toBeNull();
	});
});
