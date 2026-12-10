/**
 * The provisioning dialog of a DECT base set up by hand lists each
 * handset's login under its own heading (#1121).
 */
import { render, screen } from '@testing-library/svelte';
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { PhoneProvisioning } from '../../../src/lib/api/phones.ts';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';
import ProvisioningDialog from '../../../src/lib/phones/ProvisioningDialog.svelte';
import fixture from '../../fixtures/phones/provisioning.json';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => setStrings('en', 'ltr', en as unknown as Strings));

describe('ProvisioningDialog', () => {
	test("a base's handsets show their logins", () => {
		render(ProvisioningDialog, { data: fixture.data as unknown as PhoneProvisioning, onclose: () => {} });
		expect(screen.getByRole('heading', { name: en.phones.handset_line.replace('{slot}', '2') })).toBeTruthy();
		expect(screen.getByText('dev-18')).toBeTruthy();
		expect(screen.getByText('handset-pass-18')).toBeTruthy();
	});

	test('a desk phone shows no handset', () => {
		const data = structuredClone(fixture.data) as unknown as PhoneProvisioning;
		data.manual.handsets = [];
		render(ProvisioningDialog, { data, onclose: () => {} });
		expect(screen.queryByRole('heading', { name: en.phones.handset_line.replace('{slot}', '2') })).toBeNull();
	});
});
