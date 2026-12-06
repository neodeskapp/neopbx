/**
 * The seam for updates. Updates need signed releases (the owner's code
 * signing keys for Windows and macOS, and a signed feed), which do not
 * exist yet, so the app ships with NoUpdater and never downloads code.
 * A later updater implements Updater (electron-updater against the
 * release feed, with the signature checked) and main.ts picks it.
 */

export interface UpdateInfo {
	version: string;
	notes: string;
}

export interface Updater {
	/** Looks for a newer release; null when there is none */
	check(): Promise<UpdateInfo | null>;
	/** Downloads and installs it at the next start */
	install(info: UpdateInfo): Promise<void>;
}

export class NoUpdater implements Updater {
	check(): Promise<UpdateInfo | null> {
		return Promise.resolve(null);
	}

	install(): Promise<void> {
		return Promise.reject(new Error('updates need signed releases'));
	}
}
