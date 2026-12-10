import { cleanup, fireEvent, render } from '@testing-library/svelte';
import { flushSync } from 'svelte';
import { afterEach, expect, test, vi } from 'vitest';
import CallerAvatar from '../../../src/lib/caller/Avatar.svelte';
import {
	avatarDirectory,
	resetAvatarDirectory,
	setDirectoryVersion
} from '../../../src/lib/state/avatars.svelte.ts';
import Avatar from '../../../src/lib/ui/Avatar.svelte';

// The list is filled by hand here: no request goes out
vi.mock('../../../src/lib/api/client.ts', async (orig) => ({
	...(await orig<typeof import('../../../src/lib/api/client.ts')>()),
	api: () => new Promise(() => {})
}));

afterEach(() => {
	cleanup();
	resetAvatarDirectory();
});

const user = { id: '7', username: 'lea', display_name: 'Lea Brandt', avatar_version: 'abc123' };

test('a picture covers the initials only once it has loaded, so nothing flashes', () => {
	const { container } = render(Avatar, { user, size: 'md' });
	const box = container.querySelector('.avatar') as HTMLElement;
	const img = box.querySelector('img') as HTMLImageElement;
	expect(img.getAttribute('src')).toBe('/api/users/7/avatar?v=abc123&size=small');
	expect(img.getAttribute('alt')).toBe('');
	// While it loads: the initials show and the picture is unseen
	expect(box.textContent).toContain('LB');
	expect(img.classList.contains('is-shown')).toBe(false);
	fireEvent.load(img);
	flushSync();
	expect(img.classList.contains('is-shown')).toBe(true);
	// The coloured tint goes once the picture is there
	expect([...box.classList].some((c) => /^is-c\d$/.test(c))).toBe(false);
});

test('a large avatar loads the large copy', () => {
	const { container } = render(Avatar, { user, size: 'lg' });
	expect(container.querySelector('img')?.getAttribute('src')).toBe('/api/users/7/avatar?v=abc123');
});

test('without a picture there is no image, only the initials', () => {
	const { container } = render(Avatar, { user: { ...user, avatar_version: null } });
	expect(container.querySelector('img')).toBeNull();
	expect(container.textContent).toContain('LB');
});

test('a picture that fails to load leaves the initials and is not shown', () => {
	const { container } = render(Avatar, { user });
	const img = container.querySelector('img') as HTMLImageElement;
	fireEvent.error(img);
	flushSync();
	expect(container.querySelector('img')).toBeNull();
	expect(container.textContent).toContain('LB');
	const box = container.querySelector('.avatar') as HTMLElement;
	expect([...box.classList].some((c) => /^is-c\d$/.test(c))).toBe(true);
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
