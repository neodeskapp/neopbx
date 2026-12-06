/**
 * Conference rooms: /api/conference-rooms, the people in a room now
 * (/participants) and the moderator's actions (mute, remove, lock, mute
 * everyone, end, call someone in). Shapes as in openapi.json
 * (ConferenceRoom, ConferenceRoomPage, ConferenceLive,
 * ConferenceParticipant); docs/conferences.md describes the feature. The
 * PINs are sent, never answered.
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const ANNOUNCE = ['tones', 'names', 'none'] as const;
export type Announce = (typeof ANNOUNCE)[number];

export const ConferenceRoom = v.object({
	id: v.string(),
	department_id: v.string(),
	number: v.string(),
	name: v.string(),
	has_participant_pin: v.boolean(),
	has_moderator_pin: v.boolean(),
	max_participants: v.number(),
	wait_for_moderator: v.boolean(),
	end_with_moderator: v.boolean(),
	mute_on_join: v.boolean(),
	announce: v.picklist(ANNOUNCE),
	music_when_alone: v.boolean(),
	dtmf_passthrough: v.boolean(),
	opens_at: v.nullable(v.string()),
	closes_at: v.nullable(v.string()),
	moderator_extension_ids: v.array(v.string()),
	participants: v.number(),
	locked: v.boolean(),
	created_at: v.string(),
	updated_at: v.string()
});
export type ConferenceRoom = v.InferOutput<typeof ConferenceRoom>;
export const ConferenceRoomPage = pageOf(ConferenceRoom);
export type ConferenceRoomPage = v.InferOutput<typeof ConferenceRoomPage>;

export const Participant = v.object({
	call_id: v.string(),
	name: v.string(),
	number: v.string(),
	extension_id: v.string(),
	extension: v.string(),
	role: v.picklist(['participant', 'moderator']),
	muted: v.boolean(),
	talking: v.boolean(),
	joined_at: v.string()
});
export type Participant = v.InferOutput<typeof Participant>;

export const ConferenceLive = v.object({
	room_id: v.string(),
	locked: v.boolean(),
	started_at: v.nullable(v.string()),
	participants: v.array(Participant),
	can_moderate: v.boolean()
});
export type ConferenceLive = v.InferOutput<typeof ConferenceLive>;

/** What a create or update sends; missing members keep their value, an empty PIN removes it */
export interface RoomInput {
	department_id?: string;
	number?: string;
	name?: string;
	participant_pin?: string;
	moderator_pin?: string;
	max_participants?: number;
	wait_for_moderator?: boolean;
	end_with_moderator?: boolean;
	mute_on_join?: boolean;
	announce?: Announce;
	music_when_alone?: boolean;
	dtmf_passthrough?: boolean;
	opens_at?: string;
	closes_at?: string;
	moderator_extension_ids?: string[];
}

const room = (id: string) => `/api/conference-rooms/${encodeURIComponent(id)}`;

export function listRooms(
	query: { limit?: number; offset?: number } = {},
	signal?: AbortSignal
): Promise<ConferenceRoomPage> {
	return api(wrapped(ConferenceRoomPage), '/api/conference-rooms', { query: { ...query }, signal });
}

export function getRoom(id: string, signal?: AbortSignal): Promise<ConferenceRoom> {
	return api(wrapped(ConferenceRoom), room(id), { signal });
}

export function createRoom(body: RoomInput): Promise<ConferenceRoom> {
	return api(wrapped(ConferenceRoom), '/api/conference-rooms', { method: 'POST', body });
}

export function updateRoom(id: string, body: RoomInput): Promise<ConferenceRoom> {
	return api(wrapped(ConferenceRoom), room(id), { method: 'PATCH', body });
}

export function deleteRoom(id: string): Promise<unknown> {
	return api(v.unknown(), room(id), { method: 'DELETE' });
}

export function getLive(id: string, signal?: AbortSignal): Promise<ConferenceLive> {
	return api(wrapped(ConferenceLive), `${room(id)}/participants`, { signal });
}

export function inviteToRoom(
	id: string,
	extensionId: string,
	role: 'participant' | 'moderator'
): Promise<{ call_id: string }> {
	return api(wrapped(v.object({ call_id: v.string() })), `${room(id)}/participants`, {
		method: 'POST',
		body: { extension_id: extensionId, role }
	});
}

export function muteParticipant(id: string, callId: string, muted: boolean): Promise<ConferenceLive> {
	return api(wrapped(ConferenceLive), `${room(id)}/participants/${encodeURIComponent(callId)}`, {
		method: 'PATCH',
		body: { muted }
	});
}

export function removeParticipant(id: string, callId: string): Promise<ConferenceLive> {
	return api(wrapped(ConferenceLive), `${room(id)}/participants/${encodeURIComponent(callId)}`, {
		method: 'DELETE'
	});
}

export function lockRoom(id: string, locked: boolean): Promise<ConferenceLive> {
	return api(wrapped(ConferenceLive), `${room(id)}/lock`, { method: 'POST', body: { locked } });
}

export function muteRoom(id: string, muted: boolean): Promise<ConferenceLive> {
	return api(wrapped(ConferenceLive), `${room(id)}/mute`, { method: 'POST', body: { muted } });
}

export function endRoom(id: string): Promise<unknown> {
	return api(v.unknown(), `${room(id)}/end`, { method: 'POST' });
}
