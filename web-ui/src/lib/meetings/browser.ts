/** The real deps of a meeting session: the API and LiveKit. */

import * as api from '#lib/api/meetings.ts';
import { liveKitRoom } from './livekit.ts';
import type { SessionDeps } from './session.svelte.ts';

export function browserDeps(): SessionDeps {
	return {
		info: api.meetingInfo,
		join: api.joinMeeting,
		me: (link, key) => api.meetingMe(link, key),
		token: api.meetingToken,
		leave: api.leaveMeeting,
		participants: api.meetingParticipants,
		messages: api.meetingMessages,
		post: api.postMessage,
		act: api.actOnParticipant,
		meetingAct: api.actOnMeeting,
		hand: api.raiseHand,
		dialOut: api.dialOut,
		room: liveKitRoom,
		wait: (ms) => new Promise((resolve) => setTimeout(resolve, ms)),
		now: () => Date.now()
	};
}
