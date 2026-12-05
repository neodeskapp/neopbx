<!--
  Signed-in sessions of one account: on the account's page (an admin's
  view, account.sessions) and in Your account (one's own). Each row says
  the browser and system, the address, when it started and was last seen;
  the session of this browser is marked and has no End. End all ends
  every other session (an admin's End all ends them all).

  The parent passes the calls: load, end one, end all. The list loads
  when shown and after each change; every action says near the list that
  it worked or why not.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Session } from '#lib/api/users.ts';
	import { formatDateTime, formatRelative } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import States from '#lib/ui/States.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import { deviceOf } from './people.ts';
	import { failureText } from './step-up.svelte.ts';

	interface Props {
		load: () => Promise<Session[]>;
		/** Ends one session; left out: the rows have no End */
		end?: (id: string) => Promise<unknown>;
		/** Ends all of them and answers how many; left out: no End all */
		endAll?: () => Promise<number>;
		/** The words of End all ("Sign out everywhere…") */
		endAllLabel?: string;
		endAllConfirm?: string;
		/** The list's name for screen readers */
		label: string;
	}

	let { load, end, endAll, endAllLabel, endAllConfirm, label }: Props = $props();

	let sessions = $state.raw<Session[] | null>(null);
	let error = $state<string | null>(null);
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });
	let busy = $state('');

	async function refresh() {
		try {
			sessions = await load();
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('sessions.load_failed');
		}
	}

	$effect(() => {
		untrack(() => void refresh());
	});

	function name(s: Session): string {
		const d = deviceOf(s.user_agent);
		if (d.browser && d.system) return t('sessions.browser_on', { browser: d.browser, system: d.system });
		return d.browser || d.system || t('sessions.unknown_device');
	}

	async function endOne(s: Session) {
		if (!end) return;
		busy = s.id;
		try {
			await end(s.id);
			line = { message: t('sessions.ended_one', { name: name(s) }), tone: 'ok' };
			await refresh();
		} catch (err) {
			const text = failureText(err, t('sessions.end_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function endEvery() {
		if (!endAll) return;
		const ok = await confirm({
			title: endAllLabel ?? t('sessions.end_all'),
			message: endAllConfirm ?? t('sessions.end_all_confirm'),
			confirmLabel: t('sessions.end_all_answer'),
			danger: true
		});
		if (!ok) return;
		busy = '*';
		try {
			const n = await endAll();
			line = { message: tn('sessions.ended_count_one', 'sessions.ended_count_other', n), tone: 'ok' };
			await refresh();
		} catch (err) {
			const text = failureText(err, t('sessions.end_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}
</script>

<div class="sessions">
	{#if error}
		<States kind="error" message={error} onretry={() => void refresh()} />
	{:else if sessions === null}
		<States kind="loading" message={t('sessions.loading')} lines={2} />
	{:else if !sessions.length}
		<RowList {label}><ListRow empty title={t('sessions.empty')} /></RowList>
	{:else}
		<RowList {label}>
			{#each sessions as s (s.id)}
				{#snippet sub()}
					{s.ip
						? t('sessions.started_from', { date: formatDateTime(s.created_at), ip: s.ip })
						: t('sessions.started_at', { date: formatDateTime(s.created_at) })}
					{#if s.current}<span class="current">{t('sessions.this_browser')}</span>{/if}
				{/snippet}
				{#snippet when()}<span class="seen"
						>{t('sessions.last_seen', { time: formatRelative(s.last_seen_at) })}</span
					>{/snippet}
				{#snippet actions()}
					{#if end && !s.current}
						<Button size="sm" busy={busy === s.id} onclick={() => void endOne(s)}>{t('sessions.end')}</Button>
					{/if}
				{/snippet}
				<ListRow title={name(s)} {sub} end={when} {actions} />
			{/each}
		</RowList>
	{/if}
	<div class="sessions-foot">
		{#if endAll && sessions?.length}
			<Button variant="danger-quiet" icon={ICONS.stop} busy={busy === '*'} onclick={() => void endEvery()}
				>{endAllLabel ?? t('sessions.end_all')}</Button
			>
		{/if}
		<FormStatus message={line.message} tone={line.tone} />
	</div>
</div>

<style>
	.sessions {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.sessions-foot {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2) var(--space-3);
	}
	.current {
		display: block;
		color: var(--text);
		font-weight: 600;
	}
	.seen {
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
