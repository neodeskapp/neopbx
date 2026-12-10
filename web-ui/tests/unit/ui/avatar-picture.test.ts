import { cleanup, fireEvent, render } from '@testing-library/svelte';
import { flushSync } from 'svelte';
import { afterEach, expect, test, vi } from 'vitest';
import CallerAvatar from '../../../src/lib/caller/Avatar.svelte';
import PersonMark from '../../../src/lib/people/PersonMark.svelte';
import {
	avatarDirectory,
	resetAvatarDirectory,
	setDirectoryVersion
} from '../../../src/lib/state/avatars.svelte.ts';

// The list is filled by hand here: no request goes out
vi.mock('../../../src/lib/api/client.ts', async (orig) => ({
	...(await orig<typeof import('../../../src/lib/api/client.ts')>()),
	api: () => new Promise(() => {})
}));

afterEach(() => {
	cleanup();
	resetAvatarDirectory();
});

// PersonMark draws the console's people with AvatarPicture over the
// initials; the kit's Avatar (account menu, a person's page) is the kit's
const lea = { name: 'Lea Brandt', mark: 'good' as const, id: '7' };

test('a picture covers the initials only once it has loaded, so nothing flashes', () => {
	setDirectoryVersion('7', 'abc123', 'lea');
	const { container } = render(PersonMark, lea);
	const box = container.querySelector('.person-mark') as HTMLElement;
	const img = box.querySelector('img') as HTMLImageElement;
	expect(img.getAttribute('src')).toBe('/api/users/7/avatar?v=abc123&size=small');
	expect(img.getAttribute('alt')).toBe('');
	// While it loads: the initials show and the picture is unseen
	expect(box.textContent).toContain('LB');
	expect(img.classList.contains('is-shown')).toBe(false);
	fireEvent.load(img);
	flushSync();
	expect(img.classList.contains('is-shown')).toBe(true);
});

test('a large mark loads the large copy', () => {
	setDirectoryVersion('7', 'abc123', 'lea');
	const { container } = render(PersonMark, { ...lea, size: 'lg' });
	expect(container.querySelector('img')?.getAttribute('src')).toBe('/api/users/7/avatar?v=abc123');
});

test('without a picture there is no image, only the initials', () => {
	const { container } = render(PersonMark, lea);
	expect(container.querySelector('img')).toBeNull();
	expect(container.textContent).toContain('LB');
});

test('a picture that fails to load leaves the initials and is not shown', () => {
	setDirectoryVersion('7', 'abc123', 'lea');
	const { container } = render(PersonMark, lea);
	const img = container.querySelector('img') as HTMLImageElement;
	fireEvent.error(img);
	flushSync();
	expect(container.querySelector('img')).toBeNull();
	expect(container.textContent).toContain('LB');
});

test('the caller finds a colleague by extension number in the list', () => {
	setDirectoryVersion('9', 'v2', 'ben');
	avatarDirectory.numbers.set('202', '9');
	const { container } = render(CallerAvatar, { name: 'Ben Schulz', number: '202' });
	expect(container.querySelector('img')?.getAttribute('src')).toBe('/api/users/9/avatar?v=v2&size=small');
	expect(container.textContent).toContain('BS');
});

test('a number the list does not know draws the initials', () => {
	const { container } = render(CallerAvatar, { name: 'Ben Schulz', number: '299' });
	expect(container.querySelector('img')).toBeNull();
	expect(container.textContent).toContain('BS');
});

test('the call screen draws nothing without a picture and keeps the space until one loads', () => {
	const none = render(CallerAvatar, { name: 'Ben Schulz', number: '299', size: 'l', pictureOnly: true });
	expect(none.container.querySelector('.np-avatar')).toBeNull();
	cleanup();
	setDirectoryVersion('9', 'v2', 'ben');
	avatarDirectory.numbers.set('202', '9');
	const { container } = render(CallerAvatar, {
		name: 'Ben Schulz',
		number: '202',
		size: 'l',
		pictureOnly: true
	});
	const box = container.querySelector('.np-avatar') as HTMLElement;
	const img = box.querySelector('img') as HTMLImageElement;
	expect(img.getAttribute('src')).toBe('/api/users/9/avatar?v=v2');
	expect(box.textContent).not.toContain('BS');
	expect(box.classList.contains('waiting')).toBe(true);
	fireEvent.load(img);
	flushSync();
	expect(box.classList.contains('waiting')).toBe(false);
});
