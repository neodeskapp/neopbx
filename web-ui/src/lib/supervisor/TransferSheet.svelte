<!--
  Slide-over drawer for blind-transferring an active call or diverting a
  waiting call on Supervisor > Live: free people first, search, or any
  typed number.
-->
<script lang="ts">
	import type { SupervisorLiveAgent } from '#lib/api/supervisor.ts';
	import { formatPhone } from '#lib/i18n/format.ts';
	import { i18n, t } from '#lib/i18n/i18n.svelte.ts';
	import { agentPresenceKind, transferTargets } from '#lib/supervisor/live-board.ts';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { initials } from '#lib/util/display.ts';

	interface Props {
		open?: boolean;
		callerLabel: string;
		callerSub?: string;
		agents: readonly SupervisorLiveAgent[];
		excludeExtensionIds?: readonly string[];
		busy?: boolean;
		onselect: (number: string, label: string) => void | Promise<void>;
		onclose: () => void;
	}

	let {
		open = true,
		callerLabel,
		callerSub = '',
		agents,
		excludeExtensionIds = [],
		busy = false,
		onselect,
		onclose
	}: Props = $props();

	let query = $state('');
	const targets = $derived(transferTargets(agents, excludeExtensionIds, query));
	const trimmed = $derived(query.trim());
	const dialable = $derived(trimmed.length >= 2 && /^[+\d*#()\- ]+$/.test(trimmed));
	const exactMatch = $derived(targets.some((a) => a.number === trimmed));

	function presenceWord(agent: SupervisorLiveAgent): string {
		const kind = agentPresenceKind(agent, 'all');
		if (kind === 'available') return t('supervisor.live_agent_free');
		if (kind === 'on-call') return t('supervisor.live_agent_on_call');
		if (kind === 'away') return t('supervisor.live_agent_away');
		return t('supervisor.live_agent_offline');
	}

	function submitCustom(e: SubmitEvent) {
		e.preventDefault();
		if (!dialable || busy) return;
		void onselect(trimmed, trimmed);
	}
</script>

<Sheet
	{open}
	title={t('supervisor.transfer_title')}
	subtitle={callerSub ? `${callerLabel}, ${callerSub}` : callerLabel}
	beforeclose={() => !busy}
	{onclose}
>
	<div class="transfer-drawer">
		<form class="transfer-search" onsubmit={submitCustom}>
			<label class="sr-only" for="transfer-search-input">{t('supervisor.transfer_search')}</label>
			<div class="transfer-input-wrap">
				<input
					id="transfer-search-input"
					type="search"
					bind:value={query}
					placeholder={t('supervisor.transfer_search')}
					autocomplete="off"
				/>
			</div>
			{#if dialable && !exactMatch}
				<button type="submit" class="rail-btn sm primary" disabled={busy}>
					{t('supervisor.transfer_send_number', { number: formatPhone(trimmed) })}
				</button>
			{/if}
		</form>

		{#if targets.length > 0}
			<ul class="transfer-list" aria-label={t('supervisor.transfer_people')}>
				{#each targets as a (a.extension_id)}
					{@const kind = agentPresenceKind(a, 'all')}
					<li class="transfer-row">
						<span class="rail-avatar" aria-hidden="true">
							{initials(a.name, i18n.lang)}
							<span class={`pm pm-${kind}`}></span>
						</span>
						<div class="transfer-info">
							<span class="transfer-name">
								<span>{a.name}</span>
								<span class="transfer-ext">{a.number}</span>
							</span>
							<span class={['transfer-state', kind === 'available' && 'is-free']}>
								{presenceWord(a)}
							</span>
						</div>
						<button
							type="button"
							class="rail-btn sm"
							disabled={busy}
							onclick={() => void onselect(a.number, a.name)}
						>
							{t('supervisor.transfer_send')}
						</button>
					</li>
				{/each}
			</ul>
		{:else if !dialable}
			<p class="transfer-empty">{t('switchboard.none_match')}</p>
		{/if}
	</div>
</Sheet>

<style>
	.transfer-drawer {
		display: flex;
		flex-direction: column;
		gap: 16px;
	}
	.transfer-search {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
		align-items: center;
	}
	.transfer-input-wrap {
		flex: 1 1 200px;
		display: flex;
		align-items: center;
		height: 38px;
		padding: 0 12px;
		border: 1px solid var(--np-line-strong);
		border-radius: 10px;
		background: var(--np-bg);
	}
	.transfer-input-wrap:focus-within {
		outline: 2px solid var(--np-focus);
		outline-offset: 1px;
	}
	.transfer-input-wrap input {
		width: 100%;
		border: 0;
		background: none;
		color: var(--np-ink);
		font: inherit;
		outline: none;
	}
	.transfer-list {
		list-style: none;
		margin: 0;
		padding: 0;
		border-top: 1px solid var(--np-line);
	}
	.transfer-row {
		display: grid;
		grid-template-columns: 32px minmax(0, 1fr) auto;
		align-items: center;
		gap: 12px;
		min-height: 56px;
		padding: 10px 0;
		border-bottom: 1px solid var(--np-line);
	}
	.transfer-info {
		display: grid;
		gap: 2px;
		min-width: 0;
	}
	.transfer-name {
		display: flex;
		align-items: baseline;
		gap: 8px;
		font-size: 14px;
		font-weight: 500;
		color: var(--np-ink);
	}
	.transfer-ext {
		font-size: 13px;
		color: var(--np-ink-2);
		font-variant-numeric: var(--np-numbers);
	}
	.transfer-state {
		font-size: 13px;
		color: var(--np-ink-2);
	}
	.transfer-state.is-free {
		color: var(--np-lime-ink);
		font-weight: 500;
	}
	.transfer-empty {
		color: var(--np-ink-2);
		padding: 12px 0;
	}
	.rail-avatar {
		position: relative;
		display: grid;
		place-items: center;
		width: 32px;
		height: 32px;
		border-radius: 50%;
		border: 1px solid var(--np-line-strong);
		color: var(--np-ink-2);
		font-size: 11px;
		font-weight: 600;
		letter-spacing: 0.02em;
	}
	.pm {
		position: absolute;
		right: -1px;
		bottom: -1px;
		width: 10px;
		height: 10px;
		border-radius: 50%;
		border: 2px solid var(--np-bg);
	}
	.pm-available {
		background: var(--np-lime-ink);
	}
	.pm-on-call {
		background: var(--np-ink);
	}
	.pm-away {
		background: var(--np-bg);
		box-shadow: inset 0 0 0 1.6px var(--np-ink-2);
	}
	.pm-offline {
		background: var(--np-amber);
	}
	.rail-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: 6px;
		min-height: 32px;
		padding: 0 11px;
		border: 1px solid var(--np-line-strong);
		border-radius: 8px;
		background: var(--np-bg);
		color: var(--np-ink);
		font: inherit;
		font-size: 13px;
		font-weight: 500;
		cursor: pointer;
		white-space: nowrap;
	}
	.rail-btn.primary {
		background: var(--np-blue);
		border-color: var(--np-blue);
		color: var(--np-on-blue);
	}
	.rail-btn:hover:not(:disabled) {
		background: var(--np-hover);
	}
	.rail-btn.primary:hover:not(:disabled) {
		background: var(--np-blue-hover);
	}
	.rail-btn:disabled {
		opacity: 0.45;
		cursor: not-allowed;
	}
</style>
