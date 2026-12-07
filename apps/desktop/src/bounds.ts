/**
 * Remembers window position and size per display work area, and clamps
 * restored coordinates so a disconnected monitor never hides the window.
 */

export interface DisplayArea {
	x: number;
	y: number;
	width: number;
	height: number;
}

export interface WindowBounds {
	x: number;
	y: number;
	width: number;
	height: number;
	maximized: boolean;
}

export const MIN_WINDOW_WIDTH = 360;
export const MIN_WINDOW_HEIGHT = 560;
export const DEFAULT_WINDOW_WIDTH = 1120;
export const DEFAULT_WINDOW_HEIGHT = 760;
export const MAX_SAVED_DISPLAYS = 16;

/** Stable key for a display work area across restarts. */
export function displayKey(area: DisplayArea): string {
	return `${Math.round(area.x)},${Math.round(area.y)},${Math.round(area.width)}x${Math.round(area.height)}`;
}

/** Validates a stored bounds object from settings.json. */
export function readBounds(v: unknown): WindowBounds | null {
	if (typeof v !== 'object' || v === null || Array.isArray(v)) return null;
	const o = v as Record<string, unknown>;
	if (
		typeof o.x !== 'number' ||
		typeof o.y !== 'number' ||
		typeof o.width !== 'number' ||
		typeof o.height !== 'number' ||
		!Number.isFinite(o.x) ||
		!Number.isFinite(o.y) ||
		!Number.isFinite(o.width) ||
		!Number.isFinite(o.height)
	)
		return null;
	const width = Math.round(o.width);
	const height = Math.round(o.height);
	if (width < MIN_WINDOW_WIDTH || height < MIN_WINDOW_HEIGHT || width > 16384 || height > 16384) return null;
	return {
		x: Math.round(o.x),
		y: Math.round(o.y),
		width,
		height,
		maximized: o.maximized === true
	};
}

/** Computes how much of rect overlaps area. */
function overlapArea(rect: DisplayArea, area: DisplayArea): number {
	const x1 = Math.max(rect.x, area.x);
	const y1 = Math.max(rect.y, area.y);
	const x2 = Math.min(rect.x + rect.width, area.x + area.width);
	const y2 = Math.min(rect.y + rect.height, area.y + area.height);
	return Math.max(0, x2 - x1) * Math.max(0, y2 - y1);
}

/** Clamps a window rectangle to fit inside one target display work area. */
export function clampToArea(bounds: WindowBounds, area: DisplayArea): WindowBounds {
	const width = Math.max(Math.min(MIN_WINDOW_WIDTH, area.width), Math.min(bounds.width, area.width));
	const height = Math.max(Math.min(MIN_WINDOW_HEIGHT, area.height), Math.min(bounds.height, area.height));
	const maxX = area.x + area.width - width;
	const maxY = area.y + area.height - height;
	const x = Math.max(area.x, Math.min(bounds.x, maxX));
	const y = Math.max(area.y, Math.min(bounds.y, maxY));
	return { x: Math.round(x), y: Math.round(y), width: Math.round(width), height: Math.round(height), maximized: bounds.maximized };
}

/** Centered default bounds within the given display work area. */
export function defaultBounds(area: DisplayArea): WindowBounds {
	const width = Math.max(Math.min(MIN_WINDOW_WIDTH, area.width), Math.min(DEFAULT_WINDOW_WIDTH, area.width));
	const height = Math.max(Math.min(MIN_WINDOW_HEIGHT, area.height), Math.min(DEFAULT_WINDOW_HEIGHT, area.height));
	return {
		x: Math.round(area.x + (area.width - width) / 2),
		y: Math.round(area.y + (area.height - height) / 2),
		width: Math.round(width),
		height: Math.round(height),
		maximized: false
	};
}

/**
 * Picks the best saved bounds for the currently attached displays.
 * Checks the preferred display first, then any other attached display that
 * has saved bounds, and always clamps to an attached display work area.
 */
export function restoreBounds(
	savedMap: Readonly<Record<string, WindowBounds>>,
	displays: readonly DisplayArea[],
	primary: DisplayArea
): WindowBounds {
	const primaryKey = displayKey(primary);
	const exact = savedMap[primaryKey];
	if (exact) return clampToArea(exact, primary);
	for (const d of displays) {
		const hit = savedMap[displayKey(d)];
		if (hit) return clampToArea(hit, d);
	}
	// Legacy or shifted display geometry: find the saved bounds with best overlap
	for (const candidate of Object.values(savedMap)) {
		const host = displays.find((d) => overlapArea(candidate, d) > 0);
		if (host) return clampToArea(candidate, host);
	}
	return defaultBounds(primary);
}

/** Updates the saved bounds map for one display, capping stored entries. */
export function recordBounds(
	savedMap: Readonly<Record<string, WindowBounds>>,
	area: DisplayArea,
	bounds: WindowBounds
): Record<string, WindowBounds> {
	const key = displayKey(area);
	const clamped = clampToArea(bounds, area);
	const entries = Object.entries(savedMap).filter(([k]) => k !== key);
	entries.push([key, clamped]);
	while (entries.length > MAX_SAVED_DISPLAYS) entries.shift();
	return Object.fromEntries(entries);
}
