// The console is a single-page app: the Go server serves the fallback page
// and the JSON API; nothing is rendered on the server.
export const ssr = false;
export const prerender = false;
// URLs have no trailing slash (/extensions, /settings?tab=mail)
export const trailingSlash = 'never';
