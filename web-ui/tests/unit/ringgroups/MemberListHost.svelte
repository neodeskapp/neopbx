<!-- Binds MemberList's items so a test can read what the list holds. -->
<script lang="ts">
	import type { ExtensionChoice } from '../../../src/lib/api/ringgroups.ts';
	import MemberList from '../../../src/lib/ringgroups/MemberList.svelte';
	import type { MemberItem } from '../../../src/lib/ringgroups/groups.ts';

	interface Props {
		initial: MemberItem[];
		extensions: ExtensionChoice[];
		ordered?: boolean;
		onchange: (items: MemberItem[]) => void;
	}

	let { initial, extensions, ordered = true, onchange }: Props = $props();
	// svelte-ignore state_referenced_locally
	let items = $state(initial);
	$effect(() => onchange($state.snapshot(items)));
</script>

<MemberList
	bind:items
	{extensions}
	{ordered}
	label="Members"
	emptyText="Nobody"
	pickLabel="Choose an extension"
/>
