import { describe, expect, it } from 'vitest';
import { readState } from '../../src/bridge.ts';
import {
	fetchPicture,
	isPicturePath,
	MAX_PICTURE_BYTES,
	pictureDataUrl,
	pictureUrl
} from '../../src/pictures.ts';

const PATH = '/api/users/9/avatar?v=0a1b2c3d4e5f6a7b&size=small';
const PNG = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 1, 2, 3]);

function answer(status: number, type: string, body: Uint8Array) {
	return async () => ({
		ok: status >= 200 && status < 300,
		headers: { get: (n: string) => (n.toLowerCase() === 'content-type' ? type : null) },
		arrayBuffer: async () => body.slice().buffer
	});
}

describe('caller pictures', () => {
	it('takes only a picture address on the system itself', () => {
		expect(isPicturePath(PATH)).toBe(true);
		expect(isPicturePath('/api/users/9/avatar?v=abc')).toBe(true);
		for (const bad of [
			'https://elsewhere.example/a.png',
			'//elsewhere.example/api/users/9/avatar?v=abc',
			'/api/users/9/avatar',
			'/api/users/x/avatar?v=abc',
			'/api/users/9/avatar?v=abc&size=small&x=1',
			'/api/me',
			'javascript:alert(1)',
			42
		]) {
			expect(isPicturePath(bad), String(bad)).toBe(false);
		}
		expect(pictureUrl('https://pbx.example', PATH)).toBe('https://pbx.example' + PATH);
		expect(pictureUrl('https://pbx.example', '//evil.example/api/users/9/avatar?v=a')).toBeNull();
	});

	it('reads a JPEG or PNG answer and refuses anything else or too much', async () => {
		expect(await fetchPicture(answer(200, 'image/png', PNG), 'https://pbx.example', PATH)).toEqual(PNG);
		expect(await fetchPicture(answer(200, 'image/svg+xml', PNG), 'https://pbx.example', PATH)).toBeNull();
		expect(await fetchPicture(answer(404, 'application/json', PNG), 'https://pbx.example', PATH)).toBeNull();
		const big = new Uint8Array(MAX_PICTURE_BYTES + 1);
		expect(await fetchPicture(answer(200, 'image/jpeg', big), 'https://pbx.example', PATH)).toBeNull();
		let asked = false;
		const spy = async () => {
			asked = true;
			throw new Error('no');
		};
		expect(await fetchPicture(spy, 'https://pbx.example', 'https://evil.example/x.png')).toBeNull();
		expect(asked).toBe(false);
	});

	it('hands the window a data address of the right type', () => {
		expect(pictureDataUrl(PNG)).toMatch(/^data:image\/png;base64,/);
		expect(pictureDataUrl(new Uint8Array([0xff, 0xd8, 0xff]))).toMatch(/^data:image\/jpeg;base64,/);
	});

	it('a report with a picture elsewhere is refused as a whole', () => {
		const ok = readState({
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'a', number: '202', name: 'Ben Schulz', picture: PATH }]
		});
		expect(ok?.ringing[0]?.picture).toBe(PATH);
		const bad = readState({
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'a', number: '202', name: 'Ben Schulz', picture: 'https://evil.example/x.png' }]
		});
		expect(bad).toBeNull();
	});
});
