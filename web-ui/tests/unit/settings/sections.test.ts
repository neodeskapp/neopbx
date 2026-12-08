import { describe, expect, test } from 'vitest';
import {
	SETTINGS_SECTIONS,
	isSettingsPathAllowed,
	matchSettingsPath,
	visibleSettingsSections
} from '../../../src/lib/settings/sections.ts';

const all = () => true;

describe('SETTINGS_SECTIONS', () => {
	test('has the eight Settings sections in the Rail order', () => {
		expect(SETTINGS_SECTIONS.map((s) => s.id)).toEqual([
			'server',
			'network',
			'security',
			'mail',
			'recording',
			'backup',
			'integrations',
			'logs'
		]);
	});
});

describe('visibleSettingsSections', () => {
	test('an owner sees all eight sections and all sub-pages', () => {
		const vis = visibleSettingsSections(all);
		expect(vis).toHaveLength(8);
		expect(vis.find((s) => s.id === 'network')?.items.map((i) => i.id)).toEqual([
			'network',
			'media',
			'certificates',
			'phone-engine'
		]);
		expect(vis.find((s) => s.id === 'security')?.items.map((i) => i.id)).toEqual(['security']);
		expect(vis.find((s) => s.id === 'backup')?.items.map((i) => i.id)).toEqual(['backup']);
		expect(vis.find((s) => s.id === 'integrations')?.items.map((i) => i.id)).toEqual([
			'integrations',
			'lookup',
			'tokens',
			'api',
			'click-to-call'
		]);
	});

	test('filters out sections and sub-pages the account lacks permission for, and promotes the first visible href', () => {
		const vis = visibleSettingsSections((p) => p === 'integration.view' || p === 'log.view');
		expect(vis.map((s) => s.id)).toEqual(['security', 'integrations', 'logs']);
		expect(vis.find((s) => s.id === 'security')?.href).toBe('/admin/settings/security');
		expect(vis.find((s) => s.id === 'security')?.items.map((i) => i.id)).toEqual(['security']);
		expect(vis.find((s) => s.id === 'integrations')?.items.map((i) => i.id)).toEqual([
			'integrations',
			'lookup',
			'api'
		]);
		expect(vis.find((s) => s.id === 'logs')?.href).toBe('/admin/settings/logs/events');
		expect(vis.find((s) => s.id === 'logs')?.items.map((i) => i.id)).toEqual(['events']);
	});

	test('respects panel access denials on individual sub-pages', () => {
		const vis = visibleSettingsSections(all, (path) => path.startsWith('/admin/settings/backup'));
		expect(vis.map((s) => s.id)).not.toContain('backup');
	});

	test('Recording rules requires recording.edit rather than read-only recording.view', () => {
		const viewOnly = visibleSettingsSections((p) => p === 'server.config' || p === 'recording.view');
		expect(viewOnly.find((s) => s.id === 'recording')?.items.map((i) => i.id)).toEqual([
			'recordings',
			'speech'
		]);
		const canEdit = visibleSettingsSections((p) => p === 'recording.edit');
		expect(canEdit.find((s) => s.id === 'recording')?.items.map((i) => i.id)).toEqual(['rules']);
	});

	test('an account with no settings permissions sees nothing', () => {
		expect(visibleSettingsSections(() => false)).toEqual([]);
	});
});

describe('isSettingsPathAllowed', () => {
	test('allows /admin/settings and visible sub-pages, and refuses hidden sub-pages even when other Settings sections are allowed', () => {
		const logsOnly = visibleSettingsSections((p) => p === 'audit.view');
		expect(isSettingsPathAllowed(logsOnly, '/admin/settings')).toBe(true);
		expect(isSettingsPathAllowed(logsOnly, '/admin/settings/logs')).toBe(true);
		expect(isSettingsPathAllowed(logsOnly, '/admin/settings/logs/events')).toBe(false);
		expect(isSettingsPathAllowed(logsOnly, '/admin/settings/integrations/api')).toBe(false);

		const serverWithoutRuleEdit = visibleSettingsSections((p) => p === 'server.config');
		expect(isSettingsPathAllowed(serverWithoutRuleEdit, '/admin/settings/recording')).toBe(true);
		expect(isSettingsPathAllowed(serverWithoutRuleEdit, '/admin/settings/recording/speech')).toBe(true);
		expect(isSettingsPathAllowed(serverWithoutRuleEdit, '/admin/settings/recording/rules')).toBe(false);

		expect(isSettingsPathAllowed([], '/admin/settings')).toBe(false);
	});
});

describe('matchSettingsPath', () => {
	const vis = visibleSettingsSections(all);

	test('matches exact sub-page paths and longest prefix wins', () => {
		expect(matchSettingsPath(vis, '/admin/settings/server').item?.id).toBe('general');
		expect(matchSettingsPath(vis, '/admin/settings/server/appearance').item?.id).toBe('appearance');
		expect(matchSettingsPath(vis, '/admin/settings/network/phone-engine').item?.id).toBe('phone-engine');
		expect(matchSettingsPath(vis, '/admin/settings/security/protection').item?.id).toBe('security');
		expect(matchSettingsPath(vis, '/admin/settings/backup/system').item?.id).toBe('backup');
		expect(matchSettingsPath(vis, '/admin/settings/integrations/click-to-call').item?.id).toBe(
			'click-to-call'
		);
		expect(matchSettingsPath(vis, '/admin/settings/logs').item?.id).toBe('audit');
		expect(matchSettingsPath(vis, '/admin/settings/logs/events').item?.id).toBe('events');
	});

	test('returns nulls outside Settings', () => {
		expect(matchSettingsPath(vis, '/admin/people')).toEqual({ section: null, item: null });
	});
});
