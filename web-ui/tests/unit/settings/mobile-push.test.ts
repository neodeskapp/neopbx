import fs from 'node:fs';
import path from 'node:path';
import * as v from 'valibot';
import { expect, test } from 'vitest';
import { wrapped } from '../../../src/lib/api/client.ts';
import { Relay } from '../../../src/lib/api/mobile-push.ts';
import { answerSchema, check } from '../helpers/openapi.ts';

const goldenPath = path.resolve(
	__dirname,
	'../../../../neopbx-server/console/contract/testdata/golden/cases/mobile-push/settings.json'
);
const golden = JSON.parse(fs.readFileSync(goldenPath, 'utf8'));
const reply = golden.answers.find((answer: { status: number }) => answer.status === 200).body.json;

test('reads the recorded relay settings and delivery status', () => {
	expect(check(answerSchema('get', '/api/settings/push-relay'), reply)).toEqual([]);
	expect(v.parse(wrapped(Relay), reply).mode).toBe('default');
});

test('rejects unknown modes and an omitted failure count', () => {
	expect(v.safeParse(wrapped(Relay), { ...reply, data: { ...reply.data, mode: 'other' } }).success).toBe(
		false
	);
	const withoutFailures = structuredClone(reply);
	delete withoutFailures.data.delivery.failed;
	expect(v.safeParse(wrapped(Relay), withoutFailures).success).toBe(false);
});
