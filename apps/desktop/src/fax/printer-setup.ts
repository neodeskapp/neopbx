/**
 * Puts the printer "NeoPBX Fax" into the system and takes it out again,
 * without a driver to install (docs/desktop-fax.md):
 *
 * - Linux and macOS: a CUPS queue that CUPS builds from the printer itself
 *   (IPP Everywhere, cups.ts). An account in CUPS's admin group adds it
 *   without a password; for any other account the one action is to let it
 *   manage printers, through the system's own admin prompt (pkexec, or
 *   macOS's password dialog).
 * - Windows: a printer on Windows' IPP class driver (Add-Printer -IppURL),
 *   that only the account may print to (its security descriptor). Windows
 *   adds local printers only for administrators, so the one action asks
 *   for elevation (UAC) once.
 *
 * The secret never goes on a command line an other account could read: CUPS
 * gets it over its socket, PowerShell reads its script from standard input,
 * and the elevated PowerShell runs as an administrator.
 */

import { execFile, spawn } from 'node:child_process';
import fs from 'node:fs';
import { addFaxQueue, findCupsSocket, listFaxQueues, queueName, removeFaxQueue } from './cups.ts';

export interface PrinterRegistration {
	/** The account's name: CUPS's user, Windows' account */
	user: string;
	/** Windows: the account's security identifier (S-1-5-21-...) */
	sid: string;
	port: number;
	secret: string;
}

export type PrinterState = 'ready' | 'missing' | 'needs-admin' | 'no-spooler';
export type SetupResult = { ok: true } | { ok: false; reason: 'needs-admin' | 'no-spooler' | 'cancelled' | 'failed'; message: string };

export interface PrinterSetup {
	/** The printer's name in the system's print dialogs */
	displayName(r: PrinterRegistration): Promise<string>;
	state(r: PrinterRegistration): Promise<PrinterState>;
	/** Adds the printer with the account's own rights */
	add(r: PrinterRegistration): Promise<SetupResult>;
	/** The one action when the account's rights are not enough: the system's admin prompt, then add */
	addAsAdmin(r: PrinterRegistration): Promise<SetupResult>;
	remove(r: PrinterRegistration): Promise<SetupResult>;
}

export const PRINTER_NAME = 'NeoPBX Fax';

/** The device address CUPS keeps: the secret as the password of HTTP Basic, which CUPS hides from other accounts. */
export const cupsDeviceUri = (r: PrinterRegistration) => `ipp://fax:${r.secret}@127.0.0.1:${r.port}/ipp/print`;
/** The address Windows keeps: the secret in the path. */
export const windowsPrinterUrl = (r: PrinterRegistration) => `http://127.0.0.1:${r.port}/ipp/print/${r.secret}`;

interface Run {
	code: number;
	stdout: string;
	stderr: string;
}

function run(file: string, args: string[], input?: string, timeoutMs = 120_000): Promise<Run> {
	return new Promise((resolve) => {
		const child = spawn(file, args, { stdio: ['pipe', 'pipe', 'pipe'], windowsHide: true, timeout: timeoutMs });
		let stdout = '';
		let stderr = '';
		child.stdout.on('data', (d: Buffer) => (stdout += d.toString('utf8')));
		child.stderr.on('data', (d: Buffer) => (stderr += d.toString('utf8')));
		child.on('error', (e) => resolve({ code: -1, stdout, stderr: String(e.message) }));
		child.on('close', (code) => resolve({ code: code ?? -1, stdout, stderr }));
		child.stdin.end(input ?? '');
	});
}

// ---- CUPS

/** The groups whose members cupsd lets manage printers (SystemGroup of cups-files.conf). */
export function cupsAdminGroup(conf: string, platform: NodeJS.Platform): string {
	if (platform === 'darwin') return '_lpadmin';
	const line = conf.split('\n').find((l) => /^\s*SystemGroup\s/.test(l));
	const groups = line ? line.trim().split(/\s+/).slice(1) : [];
	// Never a group that brings sudo with it
	const safe = groups.filter((g) => !['root', 'wheel', 'sudo', 'admin', 'adm'].includes(g));
	return safe.includes('lpadmin') ? 'lpadmin' : (safe[0] ?? 'lpadmin');
}

export class CupsSetup implements PrinterSetup {
	private readonly platform: NodeJS.Platform;
	private readonly socket: () => string | null;

	constructor(platform: NodeJS.Platform, socket: () => string | null = () => findCupsSocket()) {
		this.platform = platform;
		this.socket = socket;
	}

	async displayName(r: PrinterRegistration): Promise<string> {
		const sock = this.socket();
		if (!sock) return PRINTER_NAME;
		const others = (await listFaxQueues(sock, r.user).catch(() => [])).filter((q) => q.name !== queueName(r.user));
		return others.some((q) => q.info === PRINTER_NAME) ? `${PRINTER_NAME} (${r.user})` : PRINTER_NAME;
	}

	async state(r: PrinterRegistration): Promise<PrinterState> {
		const sock = this.socket();
		if (!sock) return 'no-spooler';
		const queues = await listFaxQueues(sock, r.user);
		const mine = queues.find((q) => q.name === queueName(r.user));
		// CUPS shows the address without the password: the port tells it is this app's
		if (mine && mine.deviceUri.replace(/\/\/[^@/]*@/, '//') === `ipp://127.0.0.1:${r.port}/ipp/print`) return 'ready';
		return 'missing';
	}

	async add(r: PrinterRegistration): Promise<SetupResult> {
		const sock = this.socket();
		if (!sock) return { ok: false, reason: 'no-spooler', message: '' };
		return addFaxQueue({ socketPath: sock, user: r.user, queue: queueName(r.user), info: await this.displayName(r), deviceUri: cupsDeviceUri(r) });
	}

	async addAsAdmin(r: PrinterRegistration): Promise<SetupResult> {
		let conf = '';
		try {
			conf = fs.readFileSync('/etc/cups/cups-files.conf', 'utf8');
		} catch {
			conf = '';
		}
		const group = cupsAdminGroup(conf, this.platform);
		if (!/^[a-z_][a-z0-9_-]*$/i.test(r.user) || !/^[a-z_][a-z0-9_-]*$/i.test(group))
			return { ok: false, reason: 'failed', message: 'unusual account name' };
		const res =
			this.platform === 'darwin'
				? await run('/usr/bin/osascript', [
						'-e',
						`do shell script "/usr/sbin/dseditgroup -o edit -a ${r.user} -t user ${group}" with administrator privileges`
					])
				: await run('pkexec', ['/usr/sbin/usermod', '-aG', group, r.user]);
		// pkexec 126 and osascript -128: the person closed the prompt
		if (res.code === 126 || /-128|cancel/i.test(res.stderr)) return { ok: false, reason: 'cancelled', message: '' };
		if (res.code !== 0) return { ok: false, reason: 'failed', message: res.stderr.trim().slice(0, 300) };
		return this.add(r);
	}

	async remove(r: PrinterRegistration): Promise<SetupResult> {
		const sock = this.socket();
		if (!sock) return { ok: true };
		return removeFaxQueue(sock, r.user, queueName(r.user));
	}
}

// ---- Windows

/** A string in single quotes for PowerShell. */
export const psQuote = (s: string) => `'${s.replace(/'/g, "''")}'`;

/**
 * The security descriptor of the account's printer: Windows' default for a
 * printer with Everyone (WD) replaced by the account, so only it (and the
 * system and administrators, who manage printers) may print to it.
 */
export function printerSddl(sid: string): string {
	if (!/^S-1-[0-9-]+$/.test(sid)) throw new Error('not a security identifier');
	return (
		'O:BAG:SYD:' +
		'(A;;LCSWSDRCWDWO;;;SY)(A;OIIO;RPWPSDRCWDWO;;;SY)' +
		'(A;;LCSWSDRCWDWO;;;BA)(A;OIIO;RPWPSDRCWDWO;;;BA)' +
		'(A;OIIO;GA;;;CO)(A;OIIO;GA;;;AC)' +
		`(A;;SWRC;;;${sid})(A;CIIO;GX;;;${sid})` +
		'(A;;SWRC;;;AC)(A;CIIO;GX;;;AC)'
	);
}

/** The PowerShell that adds the printer; it prints OK or the reason. */
export function windowsAddScript(name: string, r: PrinterRegistration): string {
	return [
		"$ErrorActionPreference = 'Stop'",
		`$name = ${psQuote(name)}`,
		`$url = ${psQuote(windowsPrinterUrl(r))}`,
		'try {',
		'  $old = Get-Printer -Name $name -ErrorAction SilentlyContinue',
		'  if ($old) { Remove-Printer -Name $name }',
		'  Add-Printer -Name $name -IppURL $url',
		`  Set-Printer -Name $name -PermissionSDDL ${psQuote(printerSddl(r.sid))}`,
		"  Write-Output 'OK'",
		'} catch {',
		"  if ($_.Exception.HResult -eq -2147024891 -or $_.Exception.Message -match 'Access is denied|0x80070005|denied') { Write-Output 'DENIED' }",
		"  else { Write-Output ('FAILED ' + $_.Exception.Message) }",
		'}'
	].join('\n');
}

export function windowsRemoveScript(name: string): string {
	return [
		"$ErrorActionPreference = 'Stop'",
		'try {',
		`  $p = Get-Printer -Name ${psQuote(name)} -ErrorAction SilentlyContinue`,
		`  if ($p) { Remove-Printer -Name ${psQuote(name)} }`,
		"  Write-Output 'OK'",
		'} catch {',
		"  if ($_.Exception.Message -match 'Access is denied|0x80070005|denied') { Write-Output 'DENIED' } else { Write-Output ('FAILED ' + $_.Exception.Message) }",
		'}'
	].join('\n');
}

/** The NeoPBX fax printers with their ports, as JSON lines. */
export const WINDOWS_LIST_SCRIPT = [
	"$ErrorActionPreference = 'SilentlyContinue'",
	"Get-Printer | Where-Object { $_.Name -like 'NeoPBX Fax*' } | ForEach-Object { [pscustomobject]@{ name = $_.Name; port = $_.PortName } | ConvertTo-Json -Compress }"
].join('\n');

const POWERSHELL = 'powershell.exe';
const PS_ARGS = ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', '-'];

function readResult(out: Run): SetupResult {
	const line = out.stdout.trim().split(/\r?\n/).pop() ?? '';
	if (line === 'OK') return { ok: true };
	if (line === 'DENIED') return { ok: false, reason: 'needs-admin', message: '' };
	return { ok: false, reason: 'failed', message: (line.replace(/^FAILED /, '') || out.stderr).trim().slice(0, 300) };
}

export class WindowsSetup implements PrinterSetup {
	/** The printer names on this computer and their ports. */
	private async list(): Promise<{ name: string; port: string }[]> {
		const out = await run(POWERSHELL, PS_ARGS, WINDOWS_LIST_SCRIPT, 60_000);
		const rows: { name: string; port: string }[] = [];
		for (const line of out.stdout.split(/\r?\n/)) {
			try {
				const v = JSON.parse(line) as { name?: unknown; port?: unknown };
				if (typeof v.name === 'string') rows.push({ name: v.name, port: typeof v.port === 'string' ? v.port : '' });
			} catch {
				/* not a row */
			}
		}
		return rows;
	}

	private mine(rows: { name: string; port: string }[], r: PrinterRegistration) {
		return rows.find((p) => p.port.includes(`127.0.0.1:${r.port}/ipp/print`) || p.port.includes(r.secret));
	}

	async displayName(r: PrinterRegistration): Promise<string> {
		const rows = await this.list();
		const own = this.mine(rows, r);
		if (own) return own.name;
		return rows.some((p) => p.name === PRINTER_NAME) ? `${PRINTER_NAME} (${r.user})` : PRINTER_NAME;
	}

	async state(r: PrinterRegistration): Promise<PrinterState> {
		return this.mine(await this.list(), r) ? 'ready' : 'missing';
	}

	async add(r: PrinterRegistration): Promise<SetupResult> {
		const name = await this.displayName(r);
		return readResult(await run(POWERSHELL, PS_ARGS, windowsAddScript(name, r)));
	}

	async addAsAdmin(r: PrinterRegistration): Promise<SetupResult> {
		const name = await this.displayName(r);
		// The elevated PowerShell gets its script as an encoded command; only administrators read an elevated process's command line
		const encoded = Buffer.from(windowsAddScript(name, r).replace("Write-Output 'OK'", "Write-Output 'OK'; exit 0"), 'utf16le').toString('base64');
		const outer = [
			"$ErrorActionPreference = 'Stop'",
			'try {',
			`  $p = Start-Process -FilePath powershell.exe -Verb RunAs -WindowStyle Hidden -Wait -PassThru -ArgumentList '-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-EncodedCommand','${encoded}'`,
			"  if ($p.ExitCode -eq 0) { Write-Output 'OK' } else { Write-Output ('FAILED exit ' + $p.ExitCode) }",
			'} catch {',
			"  if ($_.Exception.Message -match 'canceled|cancelled|1223') { Write-Output 'CANCELLED' } else { Write-Output ('FAILED ' + $_.Exception.Message) }",
			'}'
		].join('\n');
		const out = await run(POWERSHELL, PS_ARGS, outer, 300_000);
		if (out.stdout.trim().endsWith('CANCELLED')) return { ok: false, reason: 'cancelled', message: '' };
		const res = readResult(out);
		if (!res.ok) return res;
		return (await this.state(r)) === 'ready' ? { ok: true } : { ok: false, reason: 'failed', message: 'the printer did not appear' };
	}

	async remove(r: PrinterRegistration): Promise<SetupResult> {
		const own = this.mine(await this.list(), r);
		if (!own) return { ok: true };
		return readResult(await run(POWERSHELL, PS_ARGS, windowsRemoveScript(own.name)));
	}
}

/** The account's security identifier on Windows, from whoami. */
export function windowsSid(): Promise<string> {
	return new Promise((resolve) => {
		execFile('whoami', ['/user', '/fo', 'csv', '/nh'], { windowsHide: true, timeout: 20_000 }, (err, stdout) => {
			const m = /"(S-1-[0-9-]+)"/.exec(String(stdout));
			resolve(err || !m ? '' : m[1]!);
		});
	});
}

export function setupFor(platform: NodeJS.Platform): PrinterSetup {
	return platform === 'win32' ? new WindowsSetup() : new CupsSetup(platform);
}
