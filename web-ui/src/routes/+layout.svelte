<script lang="ts">
	import '#lib/styles/tokens.css';
	import '#lib/brand/brand.css';
	import '#lib/styles/base.css';
	import '#lib/styles/a11y.css';
	import { onMount, type Snippet } from 'svelte';
	import A11yPanel from '#lib/shell/A11yPanel.svelte';
	import { a11y, initA11y } from '#lib/shell/a11y.svelte.ts';
	import Announcer from '#lib/ui/Announcer.svelte';
	import { revealFocus } from '#lib/ui/reveal-focus.ts';
	import { setupNeoPBXKit } from '#lib/kit-host.ts';

	let { children }: { children: Snippet } = $props();

	// The shared UI kit gets NeoPBX's data before anything draws
	setupNeoPBXKit();

	// Keyboard focus never stays half hidden under a bar or a pinned column
	onMount(() => revealFocus());
	// The accessibility settings this browser keeps (the boot script applied them before the first paint)
	onMount(() => initA11y());
</script>

<!-- One accessibility panel for every page, signed in or not -->
<A11yPanel bind:open={a11y.open} />
<!-- The live regions every status message is read from -->
<Announcer />
{@render children()}
