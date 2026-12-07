import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import { DiagnosticsLog, formatDiagnosticsReport, redact } from '../../src/diagnostics.ts';

const dirs: string[] = [];
afterAll(() => {
	for (const d of dirs) fs.rmSync(d, { recursive: true, force: true });
});

describe('redacted logs and diagnostics', () => {
	it('strips tokens, cookies, passwords, emails, URLs and phone numbers', () => {
		const raw = [
			'Authorization: Bearer secretToken1234567890',
			'cookie=sid_abc123; csrf=xyz987; password=hunter2',
			'jwt eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abc123def456',
			'call tel:+49-30-23125417 and sip:202@private.internal.corp',
			'dialled +49 30 23125 417 or 030 23125 234',
			'user clara@private-corp.de hit https://admin:pw@pbx.internal.corp/api/me?token=999'
		].join(' | ');
		const cleaned = redact(raw);

		for (const leaked of [
			'secretToken1234567890',
			'sid_abc123',
			'xyz987',
			'hunter2',
			'eyJhbGciOiJIUzI1NiJ9',
			'23125417',
			'23125 417',
			'23125 234',
			'private.internal.corp',
			'pbx.internal.corp',
			'clara@private-corp.de',
			'token=999'
		]) {
			expect(cleaned).not.toContain(leaked);
		}
		expect(cleaned).toContain('[redacted]');
		expect(cleaned).toContain('[redacted-number]');
		expect(cleaned).toContain('[redacted-email]');
		expect(cleaned).toContain('[redacted-host]');
	});

	it('writes redacted log files and builds a redacted diagnostics report', () => {
		const d = fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-diag-'));
		dirs.push(d);
		const log = new DiagnosticsLog(d);
		log.info('link.received', 'tel:+493023125417 token=secretvalue123');
		const disk = fs.readFileSync(path.join(d, 'desktop.log'), 'utf8');
		expect(disk).not.toContain('23125417');
		expect(disk).not.toContain('secretvalue123');

		const report = formatDiagnosticsReport(
			{
				generatedAt: '2026-12-07T04:00:00.000Z',
				appVersion: '0.0.92',
				electronVersion: '45.4.1',
				chromeVersion: '140.0.0.0',
				nodeVersion: '22.23.0',
				platform: 'linux',
				release: '6.8.0',
				arch: 'x64',
				language: 'en',
				packaged: true,
				systems: [
					{
						index: 1,
						active: true,
						status: 'ready',
						inCall: false,
						ringingCount: 0,
						offline: false,
						certError: false,
						retryAttempt: 0
					}
				],
				settings: {
					launchAtLogin: true,
					protocols: true,
					confirmLinks: true,
					defaultLinkSystemSet: false,
					callPageConfigured: true,
					callPageTrigger: 'answered',
					hotkeysSet: { dial: true, answer: true, hangup: false },
					hotkeyConflicts: { hangup: 'taken' },
					savedDisplays: 2
				},
				online: true,
				dndActive: false,
				powerSaveActive: false
			},
			log.list()
		);
		expect(report).toContain('NeoPBX Desktop Diagnostics (redacted)');
		expect(report).toContain('system-1: active=true status=ready');
		expect(report).toContain('callPageConfigured: true (answered)');
		expect(report).not.toContain('23125417');
		expect(report).not.toContain('secretvalue123');
	});
});
