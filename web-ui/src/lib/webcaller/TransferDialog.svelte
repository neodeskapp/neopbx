<!--
  Transfer a call: the number or name of the target, with search over
  colleagues and the phonebooks, and two ways: Transfer now (blind: the
  call goes to the target at once) or Ask first (attended: the call waits
  on hold while the target is called; Complete transfer on the call
  screen hands it over).
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import type { PhonebookEntry } from '#lib/api/phonebook.ts';
	import type { PresenceEntry } from '#lib/api/presence.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { cleanNumber, isNumberLike } from './dial.ts';
	import { searchResults } from './search.ts';

	let {
		open = $bindable(false),
		who,
		colleagues,
		entries,
		onblind,
		onattended
	}: {
		open?: boolean;
		who: string;
		colleagues: readonly PresenceEntry[];
		entries: readonly PhonebookEntry[];
		onblind: (number: string) => void;
		onattended: (number: string) => void;
	} = $props();

	let value = $state('');
	let error = $state('');
	const results = $derived(isNumberLike(value) ? [] : searchResults(value, colleagues, entries, 5));

	$effect(() => {
		if (open) {
			value = '';
			error = '';
		}
	});

	function target(): string | null {
		const n = cleanNumber(value);
		if (!n) error = t('webcaller.transfer.number_needed');
		return n;
	}

	function blind() {
		const n = target();
		if (!n) return;
		open = false;
		onblind(n);
	}

	function attended() {
		const n = target();
		if (!n) return;
		open = false;
		onattended(n);
	}
</script>

<Dialog bind:open title={t('webcaller.transfer.title', { name: who })}>
	<Field label={t('webcaller.number_label')} error={error || undefined}>
		{#snippet children(c)}
			<Input
				id={c.id}
				describedby={c.describedby}
				invalid={c.invalid}
				bind:value
				inputmode="tel"
				autocomplete="off"
			/>
		{/snippet}
	</Field>
	{#if results.length}
		<ul class="results" aria-label={t('webcaller.search.results')}>
			{#each results as r (r.key)}
				<li>
					<button type="button" class="result" onclick={() => ((value = r.number), (error = ''))}>
						<span>{r.name}</span><span class="mono muted">{r.number}</span>
					</button>
				</li>
			{/each}
		</ul>
	{/if}
	<FormStatus message={t('webcaller.transfer.hint')} tone="neutral" />
	{#snippet footer()}
		<Button variant="ghost" onclick={() => (open = false)}>{t('actions.cancel')}</Button>
		<Button onclick={attended}>{t('webcaller.transfer.ask_first')}</Button>
		<Button variant="primary" onclick={blind}>{t('webcaller.transfer.now')}</Button>
	{/snippet}
</Dialog>

<style>
	.results {
		list-style: none;
		margin: 0;
		padding: 0;
		border-top: 1px solid var(--rule);
	}
	.result {
		display: flex;
		justify-content: space-between;
		gap: var(--space-3);
		width: 100%;
		min-height: 44px;
		padding: var(--space-2) 0;
		border: 0;
		border-bottom: 1px solid var(--rule);
		background: none;
		color: var(--text);
		font: inherit;
		text-align: start;
		cursor: pointer;
	}
	.result:hover {
		background: var(--hover);
	}
	.muted {
		color: var(--text-muted);
	}
</style>
