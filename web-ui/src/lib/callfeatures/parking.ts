/**
 * The logic of the parking page without a DOM: the slot sheet's form and
 * what it sends, the parked calls in the order people take them, and the
 * rule for the two dial codes.
 */
import type { ParkedCall, ParkSlot, SlotInput } from '#lib/api/parking.ts';
import { codeValid } from './pins.ts';

export interface SlotForm {
	department_id: string;
	number: string;
	name: string;
	timeout_seconds: number;
	capacity: number;
	music_class: string;
	/** '' rings the parker, else an extension's id */
	return_to: string;
}

export function slotForm(slot: ParkSlot | null, department: string): SlotForm {
	return {
		department_id: slot?.department_id ?? department,
		number: slot?.number ?? '',
		name: slot?.name ?? '',
		timeout_seconds: slot?.timeout_seconds ?? 180,
		capacity: slot?.capacity ?? 1,
		music_class: slot?.music_class ?? '',
		return_to: slot?.return_destination?.kind === 'extension' ? slot.return_destination.id : ''
	};
}

export type SlotProblem = 'name' | 'number' | 'timeout' | 'capacity' | 'music';

/** What is wrong with a form, by field; empty when nothing is */
export function slotProblems(f: SlotForm): Partial<Record<keyof SlotForm, SlotProblem>> {
	const out: Partial<Record<keyof SlotForm, SlotProblem>> = {};
	if (!f.name.trim()) out.name = 'name';
	if (!/^[1-9][0-9]{1,7}$/.test(f.number.trim())) out.number = 'number';
	if (!Number.isInteger(f.timeout_seconds) || f.timeout_seconds < 10 || f.timeout_seconds > 3600)
		out.timeout_seconds = 'timeout';
	if (!Number.isInteger(f.capacity) || f.capacity < 1 || f.capacity > 20) out.capacity = 'capacity';
	if (f.music_class && !/^[a-z0-9_-]{1,40}$/.test(f.music_class)) out.music_class = 'music';
	return out;
}

/** What a save sends: everything for a new slot, only what changed for an edit */
export function slotInput(f: SlotForm, before: ParkSlot | null): SlotInput {
	const next: SlotInput = {
		department_id: f.department_id,
		number: f.number.trim(),
		name: f.name.trim(),
		timeout_seconds: f.timeout_seconds,
		capacity: f.capacity,
		music_class: f.music_class.trim(),
		return_destination: f.return_to ? { kind: 'extension', id: f.return_to } : null
	};
	if (!before) return next;
	const out: SlotInput = {};
	if (next.department_id !== before.department_id) out.department_id = next.department_id;
	if (next.number !== before.number) out.number = next.number;
	if (next.name !== before.name) out.name = next.name;
	if (next.timeout_seconds !== before.timeout_seconds) out.timeout_seconds = next.timeout_seconds;
	if (next.capacity !== before.capacity) out.capacity = next.capacity;
	if (next.music_class !== before.music_class) out.music_class = next.music_class;
	const was = before.return_destination?.kind === 'extension' ? before.return_destination.id : '';
	if (f.return_to !== was) out.return_destination = next.return_destination;
	return out;
}

/** A parked call with its slot, for the list of calls that wait */
export interface Waiting extends ParkedCall {
	slot: ParkSlot;
}

/** Every parked call of the slots, the one that waited longest first */
export function waitingCalls(slots: readonly ParkSlot[]): Waiting[] {
	const out: Waiting[] = [];
	for (const slot of slots) for (const c of slot.calls) out.push({ ...c, slot });
	return out.sort((a, b) => a.parked_at.localeCompare(b.parked_at));
}

/** Who waits, as one line: the name and the number, or what there is */
export function partyText(p: { name: string; number: string; extension: string }): string {
	const number = p.extension || p.number;
	if (p.name && number && p.name !== number) return `${p.name} (${number})`;
	return p.name || number;
}

export type CodesProblem = 'park' | 'retrieve' | 'overlap' | null;

/** The rule of the parking settings: valid codes, neither starting the other */
export function codesProblem(park: string, retrieve: string): CodesProblem {
	if (!codeValid(park)) return 'park';
	if (!codeValid(retrieve)) return 'retrieve';
	if (park && retrieve && (park.startsWith(retrieve) || retrieve.startsWith(park))) return 'overlap';
	return null;
}
