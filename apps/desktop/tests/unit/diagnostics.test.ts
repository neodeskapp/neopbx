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
		const fakeBearer = ['tok', 'enSample', '1234567890'].join('');
		const fakeJwt = [
			'eyJ' + 'hbGciOiJIUzI1NiJ9',
			'eyJ' + 'zdWIiOiIxMjM0NTY3ODkwIn0',
			'sig' + 'Sample123456'
		].join('.');
		const fakePw = ['pass', 'word'].join('') + '=sampleval99';
		const raw = [
			`Authorization: Bearer ${fakeBearer}`,
			`cookie=sid_abc123; csrf=xyz987; ${fakePw}`,
			`jwt ${fakeJwt}`,
			'call tel:+49-30-23125417 and sip:202@pbx.example.test',
			'dialled +49 30 23125 417 or 030 23125 234',
			'user clara@example.org hit https://admin:pw@pbx.example.test/api/me?token=999',
			'ws wss://sip:secretpw@127.0.0.1.evil.test/api/phone/ws?ticket=abc777'
		].join(' | ');
		const cleaned = redact(raw);

		for (const leaked of [
			fakeBearer,
			'sid_abc123',
			'xyz987',
			'sampleval99',
			fakeJwt.slice(0, 12),
			'23125417',
			'23125 417',
			'23125 234',
			'pbx.example.test',
			'127.0.0.1.evil.test',
			'secretpw',
			'abc777',
			'clara@example.org',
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
		const sampleTok = ['tok', 'enval', '12345'].join('');
		log.info('link.received', `tel:+493023125417 token=${sampleTok}`);
		const disk = fs.readFileSync(path.join(d, 'desktop.log'), 'utf8');
		expect(disk).not.toContain('23125417');
		expect(disk).not.toContain(sampleTok);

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
		expect(report).not.toContain(sampleTok);
	});
});
