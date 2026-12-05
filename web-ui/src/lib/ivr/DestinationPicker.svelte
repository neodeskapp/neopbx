<!--
  Where a call goes: one select of the extensions and IVR menus the person
  may see, by number, and "None" when none may be chosen. The value is
  "kind:id" (destValue); a destination the list does not know (another
  department's, a kind of a later feature) stays selectable as it is.
  Inside a Field: <DestinationPicker {...f} {targets} bind:value />.
-->
<script lang="ts">
	import type { ComponentProps } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Select from '#lib/ui/Select.svelte';
	import type { Target } from './menu.ts';

	type Props = Omit<ComponentProps<typeof Select<string>>, 'options' | 'value'> & {
		value: string;
		targets: readonly Target[];
		/** The label of the empty choice; '' offers none */
		none?: string;
	};

	let { value = $bindable(), targets, none = '', ...rest }: Props = $props();

	function label(x: Target): string {
		return x.kind === 'ivr_menu'
			? t('ivr.target_menu', { number: x.number, name: x.name })
			: t('ivr.target_extension', { number: x.number, name: x.name });
	}

	const options = $derived([
		...(none || !value ? [{ value: '', label: none || t('ivr.choose_destination'), disabled: !none }] : []),
		...targets.map((x) => ({ value: x.value, label: label(x) })),
		...(value && !targets.some((x) => x.value === value) ? [{ value, label: t('ivr.target_unknown') }] : [])
	]);
</script>

<Select {...rest} {options} bind:value />
