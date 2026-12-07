/**
 * Redacted in-memory and optional file logging plus diagnostics report export.
 * Tokens, cookies, passwords, query strings, email addresses and phone numbers
 * are stripped before anything is stored or saved to disk.
 */

import fs from 'node:fs';
import path from 'node:path';
import type { HotkeyError } from './hotkey.ts';
import type { TrayStatus } from './tray-model.ts';

export const MAX_LOG_ENTRIES = 500;
export const MAX_LOG_BYTES = 256 * 1024;

/** Scrubs tokens, credentials, query strings, emails and phone numbers from a log line. */
export function redact(input: string): string {
	let s = input;
	// Bearer / Basic / Authorization headers
	s = s.replace(/\b(authorization\s*[:=]\s*)(?:bearer|basic)\s+[^\s,;]+/gi, '$1[redacted]');
	s = s.replace(/\b(bearer|basic)\s+[A-Za-z0-9._~+/=-]{8,}/gi, '$1 [redacted]');
	// JWTs
	s = s.replace(/\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\b/g, '[redacted-token]');
	// Key=value or JSON-like secret fields
	s = s.replace(
		/((?:token|secret|password|passwd|cookie|set-cookie|csrf|session|apikey|api_key|auth)["']?\s*[:=]\s*["']?)[^\s"',;}{]+/gi,
		'$1[redacted]'
	);
	// URLs: strip credentials and query/fragment; keep scheme and host class only when needed
	s = s.replace(
		/\b((?:https?|wss?):\/\/)([^\s/@]+@)?([^\s/?#]+)([^\s]*)/gi,
		(_m, scheme: string, _auth: string, host: string, rest: string) => {
			const cleanPath = rest.split(/[?#]/)[0] ?? '';
			const hostOnly = host.replace(/:\d+$/, '');
			const safeHost =
				hostOnly === 'localhost' ||
				/^127(?:\.\d{1,3}){3}$/.test(hostOnly) ||
				hostOnly === '[::1]' ||
				hostOnly.endsWith('.example') ||
				hostOnly.endsWith('.example.com') ||
				hostOnly.endsWith('.example.org')
					? host
					: '[redacted-host]';
			return `${scheme}${safeHost}${cleanPath ? '[redacted-path]' : ''}`;
		}
	);
	// Phone links
	s = s.replace(/\b(tel|callto|sip):[^\s,;)'"]+/gi, '$1:[redacted-number]');
	// Email addresses
	s = s.replace(/\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b/g, '[redacted-email]');
	// International phone numbers (+ followed by digits and separators)
	s = s.replace(/\+\d[\d\s().-]{4,24}\d/g, '[redacted-number]');
	// Local/national phone-like digit runs (6+ digits with optional separators), preserving ISO dates
	s = s.replace(/(?<!\d{4}-\d{2}-\d{2}[T ])(?<!\d)\d(?:[\s().-]?\d){5,20}(?!\d)/g, (match) => {
		// Keep ISO-like dates such as 2026-12-07
		if (/^\d{4}-\d{2}-\d{2}$/.test(match)) return match;
		return '[redacted-number]';
	});
	return s;
}

export interface LogEntry {
	at: string;
	level: 'info' | 'warn' | 'error';
	event: string;
	detail: string;
}

export class DiagnosticsLog {
	private readonly entries: LogEntry[] = [];
	private readonly logFile: string | null;

	constructor(logDir?: string) {
		this.logFile = logDir ? path.join(logDir, 'desktop.log') : null;
	}

	log(level: LogEntry['level'], event: string, detail = ''): void {
		const entry: LogEntry = {
			at: new Date().toISOString(),
			level,
			event: redact(event),
			detail: redact(detail)
		};
		this.entries.push(entry);
		if (this.entries.length > MAX_LOG_ENTRIES) this.entries.shift();
		this.appendToFile(entry);
	}

	info(event: string, detail = ''): void {
		this.log('info', event, detail);
	}

	warn(event: string, detail = ''): void {
		this.log('warn', event, detail);
	}

	error(event: string, detail = ''): void {
		this.log('error', event, detail);
	}

	list(): readonly LogEntry[] {
		return this.entries;
	}

	private appendToFile(entry: LogEntry): void {
		if (!this.logFile) return;
		try {
			fs.mkdirSync(path.dirname(this.logFile), { recursive: true, mode: 0o700 });
			if (fs.existsSync(this.logFile) && fs.statSync(this.logFile).size > MAX_LOG_BYTES) {
				fs.renameSync(this.logFile, `${this.logFile}.1`);
			}
			const line = `${entry.at} [${entry.level}] ${entry.event}${entry.detail ? ` ${entry.detail}` : ''}\n`;
			fs.appendFileSync(this.logFile, line, { mode: 0o600 });
		} catch {
			/* ignore disk errors in logger */
		}
	}
}

export interface DiagnosticsSnapshot {
	generatedAt: string;
	appVersion: string;
	electronVersion: string;
	chromeVersion: string;
	nodeVersion: string;
	platform: string;
	release: string;
	arch: string;
	language: string;
	packaged: boolean;
	systems: Array<{
		index: number;
		active: boolean;
		status: TrayStatus;
		inCall: boolean;
		ringingCount: number;
		offline: boolean;
		certError: boolean;
		retryAttempt: number;
	}>;
	settings: {
		launchAtLogin: boolean;
		protocols: boolean;
		confirmLinks: boolean;
		defaultLinkSystemSet: boolean;
		callPageConfigured: boolean;
		callPageTrigger: string;
		hotkeysSet: { dial: boolean; answer: boolean; hangup: boolean };
		hotkeyConflicts: Partial<Record<'dial' | 'answer' | 'hangup', HotkeyError>>;
		savedDisplays: number;
	};
	online: boolean;
	dndActive: boolean;
	powerSaveActive: boolean;
}

/** Formats a redacted plain-text diagnostics report suitable for support or bug reports. */
export function formatDiagnosticsReport(
	snapshot: DiagnosticsSnapshot,
	entries: readonly LogEntry[]
): string {
	const lines: string[] = [
		'NeoPBX Desktop Diagnostics (redacted)',
		`Generated: ${snapshot.generatedAt}`,
		`App version: ${snapshot.appVersion}`,
		`Runtime: Electron ${snapshot.electronVersion}, Chromium ${snapshot.chromeVersion}, Node ${snapshot.nodeVersion}`,
		`OS: ${snapshot.platform} ${snapshot.release} (${snapshot.arch}), language ${snapshot.language}, packaged ${snapshot.packaged}`,
		`Network: ${snapshot.online ? 'online' : 'offline'}, system do not disturb: ${snapshot.dndActive}, sleep blocker: ${snapshot.powerSaveActive}`,
		'',
		'Settings',
		`  launchAtLogin: ${snapshot.settings.launchAtLogin}`,
		`  protocols: ${snapshot.settings.protocols}`,
		`  confirmLinks: ${snapshot.settings.confirmLinks}`,
		`  defaultLinkSystemSet: ${snapshot.settings.defaultLinkSystemSet}`,
		`  callPageConfigured: ${snapshot.settings.callPageConfigured} (${snapshot.settings.callPageTrigger})`,
		`  hotkeysSet: dial=${snapshot.settings.hotkeysSet.dial} answer=${snapshot.settings.hotkeysSet.answer} hangup=${snapshot.settings.hotkeysSet.hangup}`,
		`  hotkeyConflicts: ${JSON.stringify(snapshot.settings.hotkeyConflicts)}`,
		`  savedDisplays: ${snapshot.settings.savedDisplays}`,
		'',
		`Phone systems (${snapshot.systems.length})`
	];
	for (const s of snapshot.systems) {
		lines.push(
			`  system-${s.index}: active=${s.active} status=${s.status} inCall=${s.inCall} ringing=${s.ringingCount} offline=${s.offline} certError=${s.certError} retryAttempt=${s.retryAttempt}`
		);
	}
	lines.push('', `Recent log (${entries.length})`);
	for (const e of entries) {
		lines.push(
			`  ${e.at} [${e.level}] ${redact(e.event)}${e.detail ? ` ${redact(e.detail)}` : ''}`
		);
	}
	lines.push('');
	return lines.join('\n');
}
