<!--
  Admin > Home (/admin): operational triage for a running system, or the
  4-step setup guide for a new system, backed by GET /api/console/home.

  Running system: Needs attention (each item with one action leading to the
  page that fixes it, or a calm "Everything is running normally" band),
  typographic metric ribbon (up to 4 figures shaped by permissions), and
  Recent activity from the audit log. New system: server-evaluated setup
  steps with progress bar and one primary action on the next undone step.

  Loads once on entry and refreshes only on live events (never in a polling
  loop). While live updates are paused, changes wait behind NewEntries.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { getConsoleHome, type ConsoleHome } from '#lib/api/home.ts';
	import {
		activityHeadline,
		attentionCopy,
		nextSetupStepKey,
		reloadsHome,
		setupPercent,
		setupStepCopy,
		visibleFigureCount
	} from '#lib/home/home.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { HeldPushes } from '#lib/state/held-pushes.svelte.ts';
	import { setHomeAttentionCount } from '#lib/state/home-badge.svelte.ts';
	import { markUpdated } from '#lib/state/live-updates.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import NewEntries from '#lib/ui/NewEntries.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { announce } from '#lib/ui/announce.svelte.ts';

	const allowed = $derived(session.nav.some((a) => a.id === 'admin'));

	$effect(() => setPageTitle(t('server.nav.entry_home')));

	let home = $state.raw<ConsoleHome | null>(null);
	let loadError = $state<string | null>(null);
	let forbidden = $state(false);
	let generation = 0;
	let inFlight = false;
	let reloadQueued = false;
	let mounted = false;
	let activeController: AbortController | null = null;
	let pushTimer: ReturnType<typeof setTimeout> | undefined;

	async function load(force = false) {
		if (inFlight && !force) {
			reloadQueued = true;
			return;
		}
		const gen = ++generation;
		inFlight = true;
		reloadQueued = false;
		activeController?.abort();
		const controller = new AbortController();
		activeController = controller;
		const from = held.begin();
		try {
			const data = await getConsoleHome(controller.signal);
			if (gen !== generation) return;
			home = data;
			loadError = null;
			forbidden = false;
			setHomeAttentionCount(data.mode === 'running' ? data.attention.length : 0);
			markUpdated();
			held.loaded(from);
		} catch (err) {
			if (gen !== generation) return;
			if (err instanceof DOMException && err.name === 'AbortError') return;
			if (err instanceof ApiError && err.status === 403) {
				forbidden = true;
				loadError = null;
				setHomeAttentionCount(0);
				return;
			}
			const msg = err instanceof ApiError && err.status !== 500 ? err.message : t('home.load_failed');
			loadError = msg;
			announce(msg, { assertive: true });
		} finally {
			if (gen === generation) {
				inFlight = false;
				if (reloadQueued && mounted && pushTimer === undefined) {
					reloadQueued = false;
					pushTimer = setTimeout(() => {
						pushTimer = undefined;
						held.push();
					}, 500);
				}
			}
		}
	}

	const held = new HeldPushes(() => load(false));

	$effect(() => {
		if (!allowed) return;
		mounted = true;
		untrack(() => void load(true));
		const off = onConsoleEvents((e) => {
			if (!reloadsHome(e.type)) return;
			// At most one reload per half second: a burst becomes one load,
			// and steady traffic still refreshes the page.
			if (pushTimer !== undefined) return;
			pushTimer = setTimeout(() => {
				pushTimer = undefined;
				held.push();
			}, 500);
		});
		return () => {
			mounted = false;
			reloadQueued = false;
			inFlight = false;
			off();
			clearTimeout(pushTimer);
			pushTimer = undefined;
			activeController?.abort();
		};
	});

	let pageBox = $state<HTMLElement | null>(null);

	const figureCount = $derived(home ? visibleFigureCount(home) : 0);
	const nextStep = $derived(home ? nextSetupStepKey(home.setup) : null);
	const progressPct = $derived(home ? setupPercent(home.setup) : 0);
	const showBroadNormal = $derived(!!home && (home.figures.lines !== null || home.figures.version !== null));
</script>

{#if !allowed || forbidden}
	<NoAccess />
{:else}
	<div class="home-page" bind:this={pageBox}>
		<div class="home-head">
			<h1 class="home-title">{t('server.nav.entry_home')}</h1>
		</div>

		{#if !home}
			{#if loadError}
				<div class="home-state" role="alert">
					<div class="state-circle" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="24"
							height="24"
							fill="none"
							stroke="currentColor"
							stroke-width="1.75"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<circle cx="12" cy="12" r="9" />
							<path d="M12 8v5" />
							<circle cx="12" cy="16.2" r="0.6" fill="currentColor" stroke="none" />
						</svg>
					</div>
					<h2>{t('home.error_title')}</h2>
					<p class="state-msg">{loadError}</p>
					<button type="button" class="home-btn home-btn-primary" onclick={() => void load(true)}>
						{t('actions.retry')}
					</button>
				</div>
			{:else}
				<div class="home-skeleton" aria-busy="true">
					<span class="sr-only">{t('home.loading')}</span>
					<div class="skel-band"></div>
					<div class="skel-figures">
						<div class="skel-fig">
							<div class="skel-bar w-sm"></div>
							<div class="skel-bar w-md"></div>
						</div>
						<div class="skel-fig">
							<div class="skel-bar w-sm"></div>
							<div class="skel-bar w-md"></div>
						</div>
						<div class="skel-fig">
							<div class="skel-bar w-xs"></div>
							<div class="skel-bar w-md"></div>
						</div>
						<div class="skel-fig">
							<div class="skel-bar w-sm"></div>
							<div class="skel-bar w-md"></div>
						</div>
					</div>
					<div class="skel-rows">
						<div class="skel-row">
							<div class="skel-bar w-lg"></div>
							<div class="skel-bar w-xs"></div>
						</div>
						<div class="skel-row">
							<div class="skel-bar w-md"></div>
							<div class="skel-bar w-xs"></div>
						</div>
						<div class="skel-row">
							<div class="skel-bar w-lg"></div>
							<div class="skel-bar w-xs"></div>
						</div>
					</div>
				</div>
			{/if}
		{:else if home.mode === 'setup'}
			<NewEntries {held} focus={() => pageBox} />
			<section class="home-section" aria-labelledby="home-setup-heading">
				<div class="section-head is-borderless">
					<h2 id="home-setup-heading" class="section-title">
						{t('home.setup_heading', { name: home.server_name })}
					</h2>
					<span class="section-sub num">
						{t('home.setup_progress', {
							done: formatNumber(home.setup.done),
							total: formatNumber(home.setup.count)
						})}
					</span>
				</div>

				<div class="setup-progress">
					<div
						class="progress-bar"
						role="progressbar"
						aria-labelledby="home-setup-heading"
						aria-valuenow={progressPct}
						aria-valuemin={0}
						aria-valuemax={100}
					>
						<div class="progress-fill" style:width={`${progressPct}%`}></div>
					</div>
				</div>

				<ol class="setup-steps">
					{#each home.setup.steps as step, index (step.key)}
						{@const copy = setupStepCopy(step)}
						{@const isNext = step.key === nextStep}
						<li class={['setup-step', step.done && 'is-done']}>
							{#if step.done}
								<span class="step-num is-done">
									<span class="sr-only">{t('home.setup_done_label')}</span>
									<svg
										viewBox="0 0 20 20"
										width="14"
										height="14"
										fill="none"
										stroke="currentColor"
										stroke-width="2.2"
										stroke-linecap="round"
										stroke-linejoin="round"
										aria-hidden="true"
									>
										<path d="M4.5 10.5l3.5 3.5L15.5 6.5" />
									</svg>
								</span>
							{:else}
								<span class={['step-num', isNext && 'is-next']} aria-hidden="true">
									{formatNumber(index + 1)}
								</span>
							{/if}
							<div class="step-copy">
								<strong>{copy.title}</strong>
								<span>{copy.description}</span>
							</div>
							<a
								href={link(step.href)}
								class={['home-btn', isNext && 'home-btn-primary', step.done && 'home-btn-sm']}
							>
								{copy.actionLabel}
							</a>
						</li>
					{/each}
				</ol>
			</section>
		{:else}
			<NewEntries {held} focus={() => pageBox} />
			<section class="home-section" aria-labelledby="home-attention-heading">
				<div class="section-head is-borderless">
					<h2 id="home-attention-heading" class="section-title">{t('home.attention_title')}</h2>
					<span class="section-sub num">
						{tn('home.attention_count_one', 'home.attention_count_other', home.attention.length)}
					</span>
				</div>

				{#if home.attention.length > 0}
					<div class="attention-list">
						{#each home.attention as item (item.kind)}
							{@const copy = attentionCopy(item)}
							<div class={['attention-item', item.severity === 'critical' && 'is-critical']}>
								<div class="attention-copy">
									<strong>{copy.title}</strong>
									<span>{copy.detail}</span>
								</div>
								<a href={link(item.href)} class="home-btn home-btn-sm">{copy.actionLabel}</a>
							</div>
						{/each}
					</div>
				{:else}
					<div class="normal-band">
						<div class="normal-copy">
							<span class="normal-headline">
								<span class="pm pm-available" aria-hidden="true"></span>
								{t('home.all_normal_title')}
							</span>
							<p>{showBroadNormal ? t('home.all_normal_text') : t('home.all_normal_scoped')}</p>
						</div>
					</div>
				{/if}
			</section>

			{#if figureCount > 0}
				<nav class={['figures', `cols-${figureCount}`]} aria-label={t('home.figures_label')}>
					{#if home.figures.people}
						<a class="figure" href={link(home.figures.people.href)}>
							<span class="figure-val num">
								{t('home.figure_ratio', {
									part: formatNumber(home.figures.people.reachable),
									total: formatNumber(home.figures.people.count)
								})}
							</span>
							<span class="figure-label">{t('home.figure_people')}</span>
						</a>
					{/if}
					{#if home.figures.lines}
						<a class="figure" href={link(home.figures.lines.href)}>
							<span class="figure-val num">
								{t('home.figure_ratio', {
									part: formatNumber(home.figures.lines.registered),
									total: formatNumber(home.figures.lines.count)
								})}
							</span>
							<span class="figure-label">{t('home.figure_lines')}</span>
						</a>
					{/if}
					{#if home.figures.live_calls}
						<a class="figure" href={link(home.figures.live_calls.href)}>
							<span class="figure-val num">
								<span
									class={['pm', home.figures.live_calls.count > 0 ? 'pm-available' : 'pm-off']}
									aria-hidden="true"
								></span>
								{formatNumber(home.figures.live_calls.count)}
							</span>
							<span class="figure-label">{t('home.figure_live_calls')}</span>
						</a>
					{/if}
					{#if home.figures.version}
						<a class="figure" href={link(home.figures.version.href)}>
							<span class="figure-val num">{home.figures.version.current}</span>
							<span class="figure-label">
								{home.figures.version.available
									? t('home.figure_update_ready', { version: home.figures.version.available })
									: t('home.figure_up_to_date')}
							</span>
						</a>
					{/if}
				</nav>
			{/if}

			{#if home.recent_activity !== null}
				<section class="home-section" aria-labelledby="home-activity-heading">
					<div class="section-head">
						<h2 id="home-activity-heading" class="section-title">{t('home.activity_title')}</h2>
						<a href={link('/admin/settings/logs')} class="link-action">{t('home.activity_all_logs')}</a>
					</div>

					{#if home.recent_activity.length > 0}
						<ul class="activity-list">
							{#each home.recent_activity as entry (entry.id)}
								<li class="activity-row">
									<div class="activity-main">
										<span class="activity-title">{activityHeadline(entry)}</span>
										{#if entry.summary}
											<span class="activity-sub">{entry.summary}</span>
										{/if}
									</div>
									<span class="activity-meta num"><Time value={entry.at} /></span>
								</li>
							{/each}
						</ul>
					{:else}
						<p class="activity-empty">{t('home.activity_empty')}</p>
					{/if}
				</section>
			{/if}
		{/if}
	</div>
{/if}

<style>
	.home-page {
		max-width: var(--np-reading-w);
		min-width: 0;
	}
	.home-head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 20px;
		min-height: 40px;
		margin-bottom: 18px;
	}
	.home-title {
		margin: 0;
		font-family: var(--np-font-display);
		font-size: var(--title-size);
		font-weight: 500;
		line-height: var(--title-line);
		letter-spacing: -0.02em;
		color: var(--np-ink);
	}
	.num {
		font-variant-numeric: var(--np-numbers);
	}

	.home-section {
		margin-top: 24px;
	}
	.home-head + .home-section {
		margin-top: 0;
	}
	.section-head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 16px;
		padding-bottom: 10px;
		border-bottom: 1px solid var(--np-line);
	}
	.section-head.is-borderless {
		border-bottom: 0;
	}
	.section-title {
		margin: 0;
		font-family: var(--np-font-text);
		font-size: 13px;
		font-weight: 600;
		line-height: 18px;
		letter-spacing: 0.01em;
		color: var(--np-ink-2);
	}
	.section-sub {
		font-size: 12px;
		line-height: 16px;
		color: var(--np-ink-3);
	}

	/* Buttons & action links matching the Rail mock-up */
	.home-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: 7px;
		min-height: 38px;
		padding: 0 15px;
		border: 1px solid var(--np-line-strong);
		border-radius: 10px;
		background: var(--np-bg);
		color: var(--np-ink);
		font-family: var(--np-font-text);
		font-size: 14px;
		font-weight: 500;
		line-height: 1.25;
		text-decoration: none;
		white-space: nowrap;
		cursor: pointer;
		transition:
			background-color var(--np-motion-press),
			border-color var(--np-motion-press),
			transform var(--np-motion-press) var(--np-ease-out);
	}
	.home-btn:active {
		transform: scale(var(--np-press-scale));
	}
	.home-btn-sm {
		min-height: 32px;
		padding: 0 11px;
		border-radius: var(--np-radius-s);
		font-size: 13px;
	}
	.home-btn-primary {
		border-color: var(--np-blue);
		background: var(--np-blue);
		color: var(--np-on-blue);
	}
	@media (hover: hover) {
		.home-btn:hover {
			background: var(--np-hover);
			color: var(--np-ink);
		}
		.home-btn-primary:hover {
			border-color: var(--np-blue-hover);
			background: var(--np-blue-hover);
			color: var(--np-on-blue);
		}
	}

	.link-action {
		display: inline-flex;
		align-items: center;
		gap: 5px;
		padding: 4px 6px;
		border-radius: 6px;
		color: var(--np-blue-ink);
		font-size: 14px;
		font-weight: 500;
		text-decoration: none;
		white-space: nowrap;
		transition: background-color var(--np-motion-fill);
	}
	@media (hover: hover) {
		.link-action:hover {
			background: var(--np-blue-tint);
			color: var(--np-blue-ink);
		}
	}

	/* Status dots */
	.pm {
		position: relative;
		display: inline-block;
		flex: none;
		width: 9px;
		height: 9px;
		border-radius: 50%;
	}
	.pm-available {
		background: var(--np-lime-ink);
	}
	.pm-off {
		box-shadow: inset 0 0 0 1.6px var(--np-ink-3);
	}

	/* Attention items */
	.attention-list {
		display: grid;
		gap: 8px;
	}
	.attention-item {
		position: relative;
		overflow: hidden;
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: center;
		gap: 20px;
		padding-block: 14px;
		padding-inline: 20px 18px;
		border: 1px solid var(--np-line);
		border-radius: 10px;
		background: var(--np-amber-tint);
	}
	.attention-item::before {
		content: '';
		position: absolute;
		inset-inline-start: 0;
		top: 0;
		bottom: 0;
		width: 3px;
		background: var(--np-amber);
	}
	.attention-item.is-critical {
		background: var(--np-red-tint);
	}
	.attention-item.is-critical::before {
		background: var(--np-red);
	}
	.attention-copy {
		display: grid;
		gap: 3px;
		min-width: 0;
	}
	.attention-copy strong {
		font-size: 15px;
		font-weight: 600;
		line-height: 20px;
		color: var(--np-ink);
	}
	.attention-copy span {
		font-size: 13px;
		line-height: 18px;
		color: var(--np-ink-2);
	}

	/* Calm band when nothing needs attention */
	.normal-band {
		position: relative;
		overflow: hidden;
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		align-items: center;
		padding-block: 14px;
		padding-inline: 20px 18px;
		border: 1px solid var(--np-line);
		border-radius: 10px;
		background: var(--np-tint);
	}
	.normal-band::before {
		content: '';
		position: absolute;
		inset-inline-start: 0;
		top: 0;
		bottom: 0;
		width: 3px;
		background: var(--np-lime);
	}
	.normal-copy {
		display: grid;
		gap: 4px;
	}
	.normal-headline {
		display: flex;
		align-items: center;
		gap: 8px;
		font-size: 15px;
		font-weight: 600;
		line-height: 20px;
		color: var(--np-ink);
	}
	.normal-copy p {
		margin: 0;
		font-size: 13px;
		line-height: 18px;
		color: var(--np-ink-2);
	}

	/* Typographic metric ribbon */
	.figures {
		display: grid;
		margin-top: 22px;
		border-top: 1px solid var(--np-line);
		border-bottom: 1px solid var(--np-line);
	}
	.figures.cols-1 {
		grid-template-columns: minmax(0, 1fr);
	}
	.figures.cols-2 {
		grid-template-columns: repeat(2, minmax(0, 1fr));
	}
	.figures.cols-3 {
		grid-template-columns: repeat(3, minmax(0, 1fr));
	}
	.figures.cols-4 {
		grid-template-columns: repeat(4, minmax(0, 1fr));
	}
	.figure {
		display: flex;
		flex-direction: column;
		gap: 3px;
		padding-block: 14px;
		padding-inline: 0 18px;
		text-align: start;
		text-decoration: none;
		transition: background-color var(--np-motion-fill);
	}
	.figure + .figure {
		padding-inline-start: 18px;
		border-inline-start: 1px solid var(--np-line);
	}
	@media (hover: hover) {
		.figure:hover {
			background: var(--np-hover);
		}
	}
	.figure-val {
		display: inline-flex;
		align-items: center;
		gap: 10px;
		font-family: var(--np-font-display);
		font-size: 28px;
		font-weight: 500;
		line-height: 32px;
		letter-spacing: -0.02em;
		color: var(--np-ink);
	}
	.figure-label {
		font-size: 13px;
		line-height: 18px;
		color: var(--np-ink-2);
	}

	/* Recent activity */
	.activity-list {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.activity-row {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: center;
		gap: 16px;
		min-height: 52px;
		padding-block: 12px;
		border-bottom: 1px solid var(--np-line);
	}
	.activity-main {
		display: grid;
		gap: 2px;
		min-width: 0;
	}
	.activity-title {
		overflow: hidden;
		font-size: 14px;
		font-weight: 500;
		line-height: 20px;
		color: var(--np-ink);
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.activity-sub {
		overflow: hidden;
		font-size: 13px;
		line-height: 18px;
		color: var(--np-ink-2);
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.activity-meta {
		font-size: 12px;
		line-height: 16px;
		color: var(--np-ink-3);
		white-space: nowrap;
	}
	.activity-empty {
		margin: 0;
		padding-block: 18px;
		font-size: 13px;
		color: var(--np-ink-2);
	}

	/* Setup guide */
	.setup-progress {
		display: flex;
		align-items: center;
		gap: 16px;
		margin-bottom: 24px;
	}
	.progress-bar {
		flex: 1;
		height: 4px;
		border-radius: 2px;
		background: var(--np-fill);
		overflow: hidden;
	}
	.progress-fill {
		height: 100%;
		border-radius: 2px;
		background: var(--np-ink);
		transition: width var(--np-motion-sheet) var(--np-ease-out);
	}
	.setup-steps {
		margin: 0;
		padding: 0;
		border-top: 1px solid var(--np-line);
		list-style: none;
	}
	.setup-step {
		display: grid;
		grid-template-columns: 32px minmax(0, 1fr) auto;
		align-items: start;
		gap: 16px;
		padding-block: 20px;
		border-bottom: 1px solid var(--np-line);
	}
	.step-num {
		display: grid;
		place-items: center;
		width: 28px;
		height: 28px;
		margin-top: 1px;
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		font-size: 13px;
		font-weight: 600;
		font-variant-numeric: var(--np-numbers);
		color: var(--np-ink-2);
	}
	.step-num.is-done {
		border-color: var(--np-lime);
		background: var(--np-lime);
		color: var(--np-on-lime);
	}
	.step-num.is-next {
		border-color: var(--np-ink);
		background: var(--np-ink);
		color: var(--np-inverse);
	}
	.step-copy {
		display: grid;
		gap: 4px;
		min-width: 0;
	}
	.step-copy strong {
		font-size: 16px;
		font-weight: 500;
		line-height: 22px;
		color: var(--np-ink);
	}
	.step-copy span {
		font-size: 14px;
		line-height: 20px;
		color: var(--np-ink-2);
	}
	.setup-step.is-done .step-copy strong {
		color: var(--np-ink-2);
	}

	/* Error state */
	.home-state {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 10px;
		max-width: 420px;
		margin: 36px auto 0;
		padding: 40px 24px;
		text-align: center;
	}
	.state-circle {
		display: grid;
		place-items: center;
		width: 56px;
		height: 56px;
		margin-bottom: 4px;
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		color: var(--np-red-ink);
	}
	.home-state h2 {
		margin: 0;
		font-family: var(--np-font-display);
		font-size: 20px;
		font-weight: 500;
		line-height: 26px;
		color: var(--np-ink);
	}
	.state-msg {
		margin: 0 0 8px;
		font-size: 14px;
		line-height: 20px;
		color: var(--np-ink-2);
	}

	/* Loading skeleton */
	.home-skeleton {
		display: grid;
		gap: 22px;
	}
	.skel-band {
		height: 68px;
		border-radius: 10px;
		background: var(--np-fill);
		animation: skel-pulse 1.5s ease-in-out infinite;
	}
	.skel-figures {
		display: grid;
		grid-template-columns: repeat(4, minmax(0, 1fr));
		border-top: 1px solid var(--np-line);
		border-bottom: 1px solid var(--np-line);
	}
	.skel-fig {
		display: grid;
		gap: 8px;
		padding-block: 16px;
		padding-inline: 0 18px;
	}
	.skel-fig + .skel-fig {
		padding-inline-start: 18px;
		border-inline-start: 1px solid var(--np-line);
	}
	.skel-rows {
		border-top: 1px solid var(--np-line);
	}
	.skel-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 16px;
		min-height: 52px;
		padding-block: 12px;
		border-bottom: 1px solid var(--np-line);
	}
	.skel-bar {
		height: 12px;
		border-radius: 6px;
		background: var(--np-fill);
		animation: skel-pulse 1.5s ease-in-out infinite;
	}
	.skel-bar.w-xs {
		width: 64px;
	}
	.skel-bar.w-sm {
		width: 84px;
		height: 22px;
	}
	.skel-bar.w-md {
		width: 120px;
	}
	.skel-bar.w-lg {
		width: 240px;
		max-width: 65%;
	}
	@keyframes skel-pulse {
		0%,
		100% {
			opacity: 0.55;
		}
		50% {
			opacity: 1;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.skel-band,
		.skel-bar {
			animation: none;
		}
	}

	/* Phone layout (390px) */
	@media (max-width: 767px) {
		.attention-item {
			grid-template-columns: minmax(0, 1fr);
			gap: 10px;
		}
		.attention-item .home-btn {
			width: 100%;
		}
		.figures.cols-2,
		.figures.cols-3,
		.figures.cols-4 {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
		.figures.cols-2 .figure:nth-child(odd),
		.figures.cols-3 .figure:nth-child(odd),
		.figures.cols-4 .figure:nth-child(odd) {
			padding-inline-start: 0;
			border-inline-start: 0;
		}
		.figures.cols-3 .figure:nth-child(n + 3),
		.figures.cols-4 .figure:nth-child(n + 3) {
			border-top: 1px solid var(--np-line);
		}
		.skel-figures {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
		.skel-fig:nth-child(odd) {
			padding-inline-start: 0;
			border-inline-start: 0;
		}
		.skel-fig:nth-child(n + 3) {
			border-top: 1px solid var(--np-line);
		}
	}

	@media (max-width: 359px) {
		.setup-step {
			grid-template-columns: 28px minmax(0, 1fr);
			gap: 12px;
		}
		.setup-step .home-btn {
			grid-column: 2;
			justify-self: start;
		}
	}

	@media (pointer: coarse) {
		.home-btn {
			min-height: 44px;
		}
		.home-btn-sm {
			min-height: 40px;
		}
	}
</style>
