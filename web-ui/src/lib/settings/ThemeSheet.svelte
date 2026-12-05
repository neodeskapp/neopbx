<!--
  A theme of the admin's own (Settings › Appearance › Your themes): a name
  and the thirteen colours of the light and of the dark palette. A new
  theme starts from the colours in use. While the admin picks, each
  colour says which of its pairs falls below the console's contrast rule,
  and the save stays off until none does; the server checks the same
  pairs again (POST or PATCH /api/settings/appearance/themes).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { createTheme, updateTheme, type Theme, type ThemePalette } from '#lib/api/appearance.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import ColorField from '#lib/ui/ColorField.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { themeProblems } from './appearance.ts';
	import {
		EDITABLE_KEYS,
		KEY_TOKEN,
		TOKEN_KEY,
		problemsOf,
		type EditableKey,
		type Problem
	} from './contrast.ts';

	interface Props {
		/** The theme to change; null makes a new one from `start` */
		theme: Theme | null;
		start: { light: ThemePalette; dark: ThemePalette };
		name: string;
		onclose: () => void;
		onsaved: (theme: Theme) => void;
	}

	let { theme, start, name, onclose, onsaved }: Props = $props();

	const form = createForm({
		initial: untrack(() => ({
			name: theme?.name ?? name,
			light: { ...(theme?.light ?? start.light) } as ThemePalette,
			dark: { ...(theme?.dark ?? start.dark) } as ThemePalette
		})),
		validate: (v) => ({ name: v.name.trim() ? undefined : t('settings.appearance.theme_name_required') }),
		submit: async (v) => {
			const body = { name: v.name.trim(), light: v.light, dark: v.dark };
			let saved: Theme;
			try {
				saved = await withStepUp(() => (theme ? updateTheme(theme.id, body) : createTheme(body)));
			} catch (err) {
				// A cancelled step-up keeps the sheet open without a word
				if (err instanceof StepUpCancelled) return;
				throw err;
			}
			onsaved(saved);
		}
	});

	const problems = $derived(themeProblems(form.values.light, form.values.dark));

	function words(p: Problem): string {
		return t('settings.appearance.contrast_pair', {
			front: t(TOKEN_KEY[p.front] ?? p.front),
			back: t(TOKEN_KEY[p.back] ?? p.back),
			ratio: formatNumber(p.ratio, { maximumFractionDigits: 1 }),
			min: formatNumber(p.min, { maximumFractionDigits: 1 })
		});
	}

	/** The first problem of a colour, in words; '' when it reads */
	function colorError(theme: 'light' | 'dark', key: EditableKey): string {
		const own = problemsOf(
			key,
			problems.filter((p) => p.theme === theme)
		);
		const first = own[0];
		return first ? words(first) : '';
	}

	const label = (key: EditableKey) => t(TOKEN_KEY[KEY_TOKEN[key]] ?? key);
</script>

<Sheet
	wide
	title={theme ? t('settings.appearance.theme_edit_title') : t('settings.appearance.theme_new_title')}
	subtitle={theme?.name}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('settings.appearance.theme_name')} error={form.errors.name} required width="medium">
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					maxlength={60}
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		{#if problems.length}
			<Notice
				tone="warning"
				message={t('settings.appearance.theme_problems', { count: formatNumber(problems.length) })}
			/>
		{/if}
		<div class="palettes">
			{#each ['light', 'dark'] as const as which (which)}
				<FormSection
					title={t(
						which === 'light' ? 'settings.appearance.palette_light' : 'settings.appearance.palette_dark'
					)}
				>
					{#each EDITABLE_KEYS as key (key)}
						{@const error = colorError(which, key)}
						<Field label={label(key)} {error}>
							{#snippet children(f)}
								<ColorField
									id={f.id}
									describedby={f.describedby}
									invalid={!!error}
									label={label(key)}
									bind:value={form.values[which][key]}
								/>
							{/snippet}
						</Field>
					{/each}
				</FormSection>
			{/each}
		</div>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy} disabled={problems.length > 0}
			>{theme ? t('settings.appearance.theme_save') : t('settings.appearance.theme_create')}</Button
		>
	{/snippet}
</Sheet>

<style>
	.palettes {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(16rem, 1fr));
		gap: var(--space-5);
	}
</style>
