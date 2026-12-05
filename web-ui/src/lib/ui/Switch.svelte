<!--
  An on/off setting.
  It is a Checkbox, without the switch role: same label, hint and keyboard
  (Space toggles). Props are Checkbox's.
-->
<script lang="ts">
	import type { ComponentProps } from 'svelte';
	import Checkbox from './Checkbox.svelte';

	type Props = Omit<ComponentProps<typeof Checkbox>, 'inputClass'>;

	let { checked = $bindable(false), element = $bindable(null), ...rest }: Props = $props();
</script>

<Checkbox bind:checked bind:element inputClass="toggle-switch" {...rest} />
