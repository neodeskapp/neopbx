<!--
  The "More" of a Settings section: the settings few people change, closed
  until opened. A search hit or a #link inside it opens it (reveal.ts).
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import Disclosure from '#lib/ui/Disclosure.svelte';

	interface Props {
		id: string;
		title: string;
		wide?: boolean;
		children: Snippet;
	}

	let { id, title, wide = false, children }: Props = $props();
</script>

<Disclosure {id} {title} level={4} class={wide ? 'is-wide-group' : ''}>
	<div class="disclosure-body">
		{@render children()}
	</div>
</Disclosure>
