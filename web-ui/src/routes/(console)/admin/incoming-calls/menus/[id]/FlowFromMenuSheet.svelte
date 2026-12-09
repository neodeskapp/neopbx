<!--
  Turn a voice menu into a call flow (#956): the flow's number, and
  whether the numbers that send calls to the menu move to it. The server
  makes the flow, publishes it when it checks clean and says what it left
  out; the designer opens next. The menu stays.
-->
<script lang="ts">
	import { flowFromMenu, type FromMenu } from '#lib/api/callflows.ts';
	import { freeNumbers, type IVRMenu } from '#lib/api/ivr.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	interface Props {
		menu: IVRMenu;
		onclose: () => void;
		ondone: (made: FromMenu) => void;
	}

	let { menu, onclose, ondone }: Props = $props();

	const form = createForm({
		initial: { number: '', move: true },
		validate: (v) => ({
			number: /^[1-9][0-9]{1,7}$/.test(v.number.trim()) ? undefined : t('callflows.number_invalid')
		}),
		submit: async (v) => {
			const made = await flowFromMenu({ menu_id: menu.id, number: v.number.trim(), move_numbers: v.move });
			ondone(made);
		}
	});

	let suggestions = $state<string[]>([]);
	$effect(() => {
		const ctrl = new AbortController();
		freeNumbers(menu.department_id, ctrl.signal).then(
			(n) => (suggestions = n),
			() => (suggestions = [])
		);
		return () => ctrl.abort();
	});
</script>

<Sheet
	title={t('ivr.to_flow_title')}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<p class="about">{t('ivr.to_flow_about', { name: menu.name })}</p>
		<Field
			label={t('callflows.number')}
			hint={suggestions.length
				? t('callflows.number_free', { numbers: suggestions.join(', ') })
				: t('callflows.number_hint')}
			error={form.errors.number}
			required
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					inputmode="numeric"
					bind:value={form.values.number}
				/>{/snippet}
		</Field>
		<Checkbox
			label={t('ivr.to_flow_move')}
			hint={t('ivr.to_flow_move_hint')}
			bind:checked={form.values.move}
		/>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('ivr.to_flow')}</Button>
	{/snippet}
</Sheet>

<style>
	.about {
		margin: 0 0 var(--space-4);
		max-width: var(--measure);
	}
</style>
