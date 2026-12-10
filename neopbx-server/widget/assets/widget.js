/*! NeoPBX live chat widget. AGPL-3.0. docs/live-chat.md */
(function () {
	'use strict';

	// The widget a page embeds with one tag:
	//   <script src="https://pbx.example.com/widget/v1/widget.js" data-neopbx-widget="KEY" async></script>
	// It draws itself in a closed shadow root, so the page's styles cannot
	// reach it and its own cannot reach the page. It sets no cookie; the
	// visitor's token lives in sessionStorage of this tab only. Everything
	// people write is shown with textContent, never as markup.

	var LANGS = ['ar', 'cs', 'da', 'de', 'en', 'es', 'fi', 'fr', 'hi', 'hu', 'id', 'it', 'ja', 'ko', 'nb', 'nl', 'pl', 'pt', 'ro', 'sv', 'th', 'tr', 'uk', 'vi', 'zh', 'zh-TW'];
	var RTL = { ar: true };

	// pickLanguage maps the browser's languages to one of LANGS.
	function pickLanguage(list) {
		for (var i = 0; i < list.length; i++) {
			var tag = String(list[i] || '').toLowerCase();
			if (/^zh-(tw|hk|mo|hant)/.test(tag)) return 'zh-TW';
			var base = tag.split('-')[0];
			if (base === 'no' || base === 'nn') base = 'nb';
			if (LANGS.indexOf(base) >= 0) return base;
		}
		return 'en';
	}

	// SHA-256 of a text, as 8 words; small and synchronous, for the proof
	// of work (crypto.subtle is asynchronous and slow per call).
	var K = [];
	(function () {
		var n = 2, found = 0;
		function frac(x) { return ((x - Math.floor(x)) * 4294967296) | 0; }
		while (found < 64) {
			var prime = true;
			for (var d = 2; d * d <= n; d++) if (n % d === 0) { prime = false; break; }
			if (prime) K[found++] = frac(Math.pow(n, 1 / 3));
			n++;
		}
	})();
	function utf8(s) {
		return unescape(encodeURIComponent(s));
	}
	function sha256(text) {
		var s = utf8(text), l = s.length, words = [], i;
		for (i = 0; i < l; i++) words[i >> 2] |= s.charCodeAt(i) << (24 - (i % 4) * 8);
		words[l >> 2] |= 0x80 << (24 - (l % 4) * 8);
		var total = (((l + 8) >> 6) + 1) * 16;
		for (i = (l >> 2) + 1; i < total; i++) words[i] = words[i] | 0;
		words[total - 1] = l * 8;
		var h = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19];
		var w = new Array(64);
		for (var j = 0; j < total; j += 16) {
			var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
			for (i = 0; i < 64; i++) {
				if (i < 16) w[i] = words[j + i] | 0;
				else {
					var x = w[i - 15], y = w[i - 2];
					w[i] = (((x >>> 7) | (x << 25)) ^ ((x >>> 18) | (x << 14)) ^ (x >>> 3)) + w[i - 7] +
						(((y >>> 17) | (y << 15)) ^ ((y >>> 19) | (y << 13)) ^ (y >>> 10)) + w[i - 16] | 0;
				}
				var t1 = hh + (((e >>> 6) | (e << 26)) ^ ((e >>> 11) | (e << 21)) ^ ((e >>> 25) | (e << 7))) + ((e & f) ^ (~e & g)) + K[i] + w[i] | 0;
				var t2 = (((a >>> 2) | (a << 30)) ^ ((a >>> 13) | (a << 19)) ^ ((a >>> 22) | (a << 10))) + ((a & b) ^ (a & c) ^ (b & c)) | 0;
				hh = g; g = f; f = e; e = d + t1 | 0; d = c; c = b; b = a; a = t1 + t2 | 0;
			}
			h[0] = h[0] + a | 0; h[1] = h[1] + b | 0; h[2] = h[2] + c | 0; h[3] = h[3] + d | 0;
			h[4] = h[4] + e | 0; h[5] = h[5] + f | 0; h[6] = h[6] + g | 0; h[7] = h[7] + hh | 0;
		}
		return h;
	}
	function zeroBits(h, bits) {
		if (bits > 32) return h[0] === 0 && (h[1] >>> (64 - bits)) === 0;
		return bits <= 0 || (h[0] >>> (32 - bits)) === 0;
	}
	// solve finds the answer to a proof of work in slices, so the page
	// stays responsive.
	function solve(token, bits, done) {
		var n = 0;
		function slice() {
			var end = n + 20000;
			for (; n < end; n++) {
				if (zeroBits(sha256(token + ':' + n), bits)) return done(String(n));
			}
			setTimeout(slice, 0);
		}
		slice();
	}

	var CSS = [
		':host{all:initial}',
		'*{box-sizing:border-box}',
		'.w{--c:#1f5fbf;--bg:#fff;--fg:#1d2433;--mu:#5b6475;--bd:#d5d9e0;--in:#f3f5f8;position:fixed;inset-block-end:16px;inset-inline-end:16px;z-index:2147483000;',
		'font:15px/1.4 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:var(--fg)}',
		'.w.start{inset-inline-end:auto;inset-inline-start:16px}',
		'.w.dark{--bg:#1b2230;--fg:#e8ebf1;--mu:#a9b1c1;--bd:#3a4458;--in:#252e3f}',
		'@media (prefers-color-scheme:dark){.w.auto{--bg:#1b2230;--fg:#e8ebf1;--mu:#a9b1c1;--bd:#3a4458;--in:#252e3f}}',
		'@media (max-width:480px){.w.nomobile{display:none}}',
		'button{font:inherit;cursor:pointer;min-height:44px;border-radius:4px}',
		'button:focus-visible,textarea:focus-visible,input:focus-visible{outline:2px solid var(--c);outline-offset:2px}',
		'.l{background:var(--c);color:#fff;border:0;padding:0 18px;border-radius:24px;min-width:56px;height:56px;display:flex;align-items:center;gap:8px;box-shadow:0 2px 6px rgba(0,0,0,.25)}',
		'.l svg{width:24px;height:24px;fill:currentColor}',
		'.p{position:absolute;inset-block-end:68px;inset-inline-end:0;width:min(380px,calc(100vw - 32px));height:min(560px,calc(100vh - 100px));',
		'background:var(--bg);border:1px solid var(--bd);border-radius:4px;display:flex;flex-direction:column;overflow:hidden;box-shadow:0 4px 16px rgba(0,0,0,.2)}',
		'.start .p{inset-inline-end:auto;inset-inline-start:0}',
		'.h{display:flex;align-items:center;gap:8px;padding:8px 8px 8px 16px;background:var(--c);color:#fff}',
		'.h h2{flex:1;margin:0;font-size:16px;font-weight:600}',
		'.x{background:transparent;border:0;color:#fff;width:44px;font-size:22px}',
		'.b{flex:1;overflow-y:auto;padding:12px 16px;display:flex;flex-direction:column;gap:8px}',
		'.n{color:var(--mu);font-size:13px}',
		'.m{max-width:85%;padding:8px 12px;border-radius:4px;white-space:pre-wrap;overflow-wrap:anywhere;background:var(--in)}',
		'.m.in{align-self:flex-end;background:var(--c);color:#fff}',
		'.m .a{display:block;font-size:12px;color:var(--mu);margin-block-end:2px}',
		'.m.in .a{color:#e8eefb}',
		'.s{align-self:center;color:var(--mu);font-size:13px;text-align:center}',
		'form{display:flex;flex-direction:column;gap:8px}',
		'label{display:flex;flex-direction:column;gap:4px;font-size:13px;color:var(--mu)}',
		'input,textarea{font:inherit;color:var(--fg);background:var(--bg);border:1px solid var(--bd);border-radius:4px;padding:8px;min-height:44px}',
		'textarea{resize:none}',
		'.f{border-top:1px solid var(--bd);padding:8px;display:flex;gap:8px;align-items:flex-end}',
		'.f textarea{flex:1;height:44px;max-height:120px}',
		'.pr{background:var(--c);color:#fff;border:0;padding:0 16px}',
		'.se{background:transparent;color:var(--fg);border:1px solid var(--bd);padding:0 12px}',
		'.row{display:flex;gap:8px;flex-wrap:wrap}',
		'.e{color:#b3261e;font-size:13px}',
		'.dark .e,.auto .e{color:#f2b8b5}',
		'@media (prefers-color-scheme:light){.auto .e{color:#b3261e}}',
		'.cb{display:flex;align-items:center;gap:8px;padding:8px 16px;border-top:1px solid var(--bd)}',
		'.cb .st{flex:1}',
		'@media (prefers-reduced-motion:no-preference){.p{transition:opacity .15s}}',
		'[hidden]{display:none!important}',
		'.vh{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap}'
	].join('');

	var CHAT_ICON = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H8l-4 4V6a2 2 0 0 1 2-2z"/></svg>';

	function el(tag, cls, text) {
		var e = document.createElement(tag);
		if (cls) e.className = cls;
		if (text != null) e.textContent = text;
		return e;
	}

	function store(key, value) {
		try {
			if (value === undefined) return window.sessionStorage.getItem(key);
			if (value === null) window.sessionStorage.removeItem(key);
			else window.sessionStorage.setItem(key, value);
		} catch (e) {
			return null;
		}
	}

	// Widget runs one widget.
	function Widget(base, key, mount) {
		this.base = base;
		this.key = key;
		this.mount = mount;
		this.api = base + '/widget/v1/w/' + encodeURIComponent(key) + '/';
		this.tokenKey = 'neopbx-widget:' + key;
		this.token = store(this.tokenKey) || '';
		this.after = '';
		this.pow = null;
		this.polling = false;
		this.answered = false;
		this.ended = false;
	}

	Widget.prototype.t = function (k) {
		return (this.texts && this.texts[k]) || k;
	};

	// post sends a "simple" request: text/plain JSON, no cookie, so the
	// browser sends no preflight.
	Widget.prototype.post = function (path, body) {
		return fetch(this.api + path, {
			method: 'POST', mode: 'cors', credentials: 'omit', cache: 'no-store',
			headers: { 'Content-Type': 'text/plain;charset=UTF-8' }, body: JSON.stringify(body || {})
		}).then(function (r) {
			return r.json().catch(function () { return {}; }).then(function (j) {
				if (!r.ok || !j.success) {
					var err = new Error(j.code || 'http_' + r.status);
					err.code = j.code || '';
					err.status = r.status;
					throw err;
				}
				return j.data;
			});
		});
	};

	Widget.prototype.start = function () {
		var self = this;
		var lang = pickLanguage(navigator.languages || [navigator.language]);
		return fetch(this.api + 'config?lang=' + encodeURIComponent(lang), { credentials: 'omit', mode: 'cors' })
			.then(function (r) { return r.json(); })
			.then(function (j) {
				if (!j.success) throw new Error(j.code);
				self.cfg = j.data;
				return fetch(self.base + '/widget/v1/lang/' + self.cfg.language + '.json', { credentials: 'omit', mode: 'cors' });
			})
			.then(function (r) { return r.json(); })
			.then(function (texts) {
				self.texts = texts;
				self.draw();
			});
	};

	// challenge gets and solves a challenge ahead of time.
	Widget.prototype.challenge = function () {
		var self = this;
		if (this.pow) return this.pow;
		this.pow = this.post('challenge').then(function (c) {
			if (c.kind !== 'proof_of_work') return { challenge: c.token, answer: '' };
			return new Promise(function (resolve) {
				solve(c.token, c.bits, function (answer) { resolve({ challenge: c.token, answer: answer }); });
			});
		});
		this.pow.catch(function () { self.pow = null; });
		return this.pow;
	};

	Widget.prototype.draw = function () {
		var self = this, cfg = this.cfg, look = cfg.look;
		var root = this.mount.attachShadow ? this.mount.attachShadow({ mode: 'closed' }) : this.mount;
		if (root.adoptedStyleSheets !== undefined && typeof CSSStyleSheet === 'function') {
			try {
				var sheet = new CSSStyleSheet();
				sheet.replaceSync(CSS);
				root.adoptedStyleSheets = [sheet];
			} catch (e) {
				root.appendChild(el('style', '', CSS));
			}
		} else root.appendChild(el('style', '', CSS));
		var w = el('div', 'w ' + look.theme + (look.position === 'start' ? ' start' : '') + (look.show_on_mobile ? '' : ' nomobile'));
		w.style.setProperty('--c', look.color);
		w.setAttribute('dir', RTL[cfg.language] ? 'rtl' : 'ltr');
		w.setAttribute('lang', cfg.language);
		var title = cfg.texts.title || this.t('title');
		var launcher = el('button', 'l');
		launcher.type = 'button';
		launcher.setAttribute('aria-expanded', 'false');
		launcher.setAttribute('aria-label', this.t('open'));
		launcher.innerHTML = CHAT_ICON;
		if (look.style === 'bar') launcher.appendChild(el('span', '', title));
		var panel = el('div', 'p');
		panel.hidden = true;
		panel.setAttribute('role', 'dialog');
		panel.setAttribute('aria-label', title);
		var head = el('div', 'h');
		head.appendChild(el('h2', '', title));
		var close = el('button', 'x', '×');
		close.type = 'button';
		close.setAttribute('aria-label', this.t('close'));
		head.appendChild(close);
		this.body = el('div', 'b');
		this.log = el('div', 'b');
		this.log.setAttribute('role', 'log');
		this.log.setAttribute('aria-live', 'polite');
		this.log.setAttribute('aria-label', this.t('messages'));
		this.log.style.padding = '0';
		this.log.style.overflow = 'visible';
		this.callBar = el('div', 'cb');
		this.callBar.hidden = true;
		this.foot = el('div', '');
		panel.appendChild(head);
		panel.appendChild(this.body);
		panel.appendChild(this.callBar);
		panel.appendChild(this.foot);
		w.appendChild(panel);
		w.appendChild(launcher);
		root.appendChild(w);
		this.panel = panel;
		this.launcher = launcher;
		function toggle(open) {
			panel.hidden = !open;
			launcher.setAttribute('aria-expanded', String(open));
			if (open) {
				self.open();
				var f = panel.querySelector('textarea,input,button.pr');
				if (f) f.focus();
			} else launcher.focus();
		}
		launcher.addEventListener('click', function () { toggle(panel.hidden); });
		close.addEventListener('click', function () { toggle(false); });
		panel.addEventListener('keydown', function (e) {
			if (e.key === 'Escape') toggle(false);
		});
		if (this.token) toggle(true);
	};

	// open shows what fits: the running chat, the pre-chat form, or the
	// offline form.
	Widget.prototype.open = function () {
		if (this.opened) return;
		this.opened = true;
		var cfg = this.cfg;
		this.body.textContent = '';
		if (cfg.texts.privacy_notice) this.body.appendChild(el('p', 'n', cfg.texts.privacy_notice));
		if (this.token) {
			this.body.appendChild(this.log);
			this.composer();
			this.poll();
			return;
		}
		if (cfg.busy) {
			// As many visitors wait as the widget holds: no new chat, but a
			// message of the offline form, which has room of its own.
			this.body.appendChild(el('p', '', this.t('busy')));
			if (cfg.offline_form) this.offlineForm();
			return;
		}
		if (!cfg.online) {
			this.body.appendChild(el('p', '', cfg.texts.greeting_offline || this.t('greeting_offline')));
			if (cfg.offline_form) this.offlineForm();
			return;
		}
		this.body.appendChild(el('p', '', cfg.texts.greeting_online || this.t('greeting_online')));
		this.body.appendChild(this.log);
		this.challenge();
		this.prechat();
	};

	Widget.prototype.field = function (form, name, state, type) {
		if (state === 'off') return null;
		var label = el('label', '', this.t(name) + (state === 'required' ? '' : ' (' + this.t('optional') + ')'));
		var input = el(type === 'textarea' ? 'textarea' : 'input');
		if (type !== 'textarea') input.type = type;
		input.name = name;
		if (state === 'required') input.required = true;
		input.autocomplete = name === 'phone' ? 'tel' : name;
		label.appendChild(input);
		form.appendChild(label);
		return input;
	};

	Widget.prototype.error = function (where, err) {
		var code = (err && err.code) || '';
		var key = code === 'widget_rate_limited' ? 'error_rate' : code === 'widget_busy' ? 'busy' :
			code === 'widget_offline' ? 'error_offline' : code === 'widget_session_not_found' ? 'error_ended' : 'error_generic';
		var p = where.querySelector('.e') || el('p', 'e');
		p.setAttribute('role', 'alert');
		p.textContent = this.t(key);
		where.appendChild(p);
		if (code === 'widget_session_not_found') this.reset();
	};

	Widget.prototype.page = function () {
		return { page_url: location.href.slice(0, 1000), page_title: document.title.slice(0, 200) };
	};

	// prechat asks the fields the widget wants with the first message.
	Widget.prototype.prechat = function () {
		var self = this, p = this.cfg.prechat;
		var form = el('form');
		form.noValidate = false;
		var name = this.field(form, 'name', p.name, 'text');
		var email = this.field(form, 'email', p.email, 'email');
		var phone = this.field(form, 'phone', p.phone, 'tel');
		var msg = this.field(form, 'message', 'required', 'textarea');
		msg.maxLength = this.cfg.max_message_runes;
		var send = el('button', 'pr', this.t('start'));
		send.type = 'submit';
		form.appendChild(send);
		this.foot.textContent = '';
		this.foot.appendChild(form);
		form.style.padding = '8px 16px';
		form.addEventListener('submit', function (e) {
			e.preventDefault();
			send.disabled = true;
			send.textContent = self.t('checking');
			self.challenge().then(function (c) {
				var body = self.page();
				body.challenge = c.challenge;
				body.answer = c.answer;
				body.referrer = document.referrer.slice(0, 1000);
				body.language = self.cfg.language;
				body.text = msg.value;
				if (name) body.name = name.value;
				if (email) body.email = email.value;
				if (phone) body.phone = phone.value;
				self.pow = null;
				return self.post('sessions', body);
			}).then(function (s) {
				self.token = s.token;
				store(self.tokenKey, s.token);
				self.composer();
				self.poll();
			}).catch(function (err) {
				self.pow = null;
				send.disabled = false;
				send.textContent = self.t('start');
				self.error(form, err);
				self.challenge();
			});
		});
	};

	// composer is the box for the next message, with the call and end
	// buttons.
	Widget.prototype.composer = function () {
		var self = this;
		this.foot.textContent = '';
		var actions = el('div', 'row');
		actions.style.padding = '0 8px';
		if (this.cfg.call_online) {
			var call = el('button', 'se', this.t('call'));
			call.type = 'button';
			call.addEventListener('click', function () { self.call(); });
			actions.appendChild(call);
			this.callButton = call;
		}
		var end = el('button', 'se', this.t('end_chat'));
		end.type = 'button';
		end.addEventListener('click', function () {
			self.post('end', { token: self.token }).then(function () { self.finish(); }, function (err) { self.error(self.foot, err); });
		});
		actions.appendChild(end);
		var form = el('form', 'f');
		var box = el('textarea');
		box.rows = 1;
		box.maxLength = this.cfg.max_message_runes;
		box.placeholder = this.t('message_placeholder');
		box.setAttribute('aria-label', this.t('message'));
		var send = el('button', 'pr', this.t('send'));
		send.type = 'submit';
		form.appendChild(box);
		form.appendChild(send);
		box.addEventListener('keydown', function (e) {
			if (e.key === 'Enter' && !e.shiftKey) {
				e.preventDefault();
				form.requestSubmit ? form.requestSubmit() : send.click();
			}
		});
		form.addEventListener('submit', function (e) {
			e.preventDefault();
			var text = box.value.trim();
			if (!text) return;
			send.disabled = true;
			self.post('messages', { token: self.token, text: text }).then(function (m) {
				box.value = '';
				send.disabled = false;
				self.show([m]);
				box.focus();
			}, function (err) {
				send.disabled = false;
				self.error(self.foot, err);
			});
		});
		this.foot.appendChild(actions);
		this.foot.appendChild(form);
		if (this.body.lastChild !== this.log && !this.log.parentNode) this.body.appendChild(this.log);
	};

	// show adds messages to the log, as text.
	Widget.prototype.show = function (list) {
		for (var i = 0; i < list.length; i++) {
			var m = list[i];
			if (this.seen && this.seen[m.id]) continue;
			(this.seen = this.seen || {})[m.id] = true;
			if (+m.id > +(this.after || 0)) this.after = m.id;
			if (m.direction === 'system') {
				if (m.code === 'missed') this.missed = true;
				this.log.appendChild(el('p', 's', this.t(m.code)));
				continue;
			}
			if (m.direction === 'out') this.answered = true;
			var b = el('div', 'm ' + m.direction);
			b.appendChild(el('span', 'a', m.direction === 'in' ? this.t('you') : m.author || this.t('agent')));
			b.appendChild(document.createTextNode(m.text));
			this.log.appendChild(b);
		}
		this.body.scrollTop = this.body.scrollHeight;
	};

	Widget.prototype.poll = function () {
		var self = this;
		if (this.polling || !this.token) return;
		this.polling = true;
		var delay = 1000;
		function next() {
			if (!self.token) {
				self.polling = false;
				return;
			}
			var body = self.page();
			body.token = self.token;
			body.after_id = self.after;
			self.post('poll', body).then(function (p) {
				delay = 1000;
				self.show(p.messages);
				if (p.waiting && !self.offered && self.cfg.call_online && !self.answered) self.offerCall();
				if (p.ended) {
					self.polling = false;
					self.finish();
					return;
				}
				next();
			}, function (err) {
				if (err.code === 'widget_session_not_found') {
					self.polling = false;
					self.reset();
					return;
				}
				delay = Math.min(delay * 2, 30000);
				setTimeout(next, delay);
			});
		}
		next();
	};

	// offerCall says, after a minute without an answer, that a call works
	// too (inventory CHAT-15).
	Widget.prototype.offerCall = function () {
		var self = this;
		if (this.offerTimer) return;
		this.offerTimer = setTimeout(function () {
			if (self.answered || self.ended) return;
			self.offered = true;
			self.log.appendChild(el('p', 's', self.t('offer_call')));
		}, 60000);
	};

	Widget.prototype.reset = function () {
		this.token = '';
		store(this.tokenKey, null);
	};

	// finish shows the end: rating and transcript.
	Widget.prototype.finish = function () {
		var self = this;
		if (this.ended) return;
		this.ended = true;
		var token = this.token;
		this.reset();
		if (this.hangup) this.hangup();
		this.foot.textContent = '';
		if (this.missed && this.cfg.offline_form) {
			// Nobody answered in time: a message instead.
			this.missed = false;
			this.offlineForm();
			return;
		}
		var box = el('form');
		box.style.padding = '8px 16px';
		if (this.cfg.ratings_enabled && this.answered) {
			var q = el('p', '', this.t('rate_question'));
			q.id = 'rq';
			box.appendChild(q);
			var row = el('div', 'row');
			row.setAttribute('role', 'group');
			row.setAttribute('aria-labelledby', 'rq');
			['good', 'bad'].forEach(function (r) {
				var b = el('button', 'se', self.t('rate_' + r));
				b.type = 'button';
				b.setAttribute('aria-pressed', 'false');
				b.addEventListener('click', function () {
					self.rating = r;
					row.querySelectorAll('button').forEach(function (x) { x.setAttribute('aria-pressed', String(x === b)); });
				});
				row.appendChild(b);
			});
			box.appendChild(row);
			var comment = this.field(box, 'comment', 'optional', 'textarea');
			var send = el('button', 'pr', this.t('rate_send'));
			send.type = 'submit';
			box.appendChild(send);
			box.addEventListener('submit', function (e) {
				e.preventDefault();
				if (!self.rating) return;
				self.post('rating', { token: token, rating: self.rating, comment: comment.value }).then(function () {
					box.textContent = '';
					box.appendChild(el('p', 's', self.t('rate_thanks')));
				}, function (err) { self.error(box, err); });
			});
		}
		this.foot.appendChild(box);
		if (this.cfg.transcript_enabled && this.answered) {
			var tf = el('form');
			tf.style.padding = '0 16px 8px';
			var mail = this.field(tf, 'transcript_email', 'required', 'email');
			var go = el('button', 'se', this.t('transcript'));
			go.type = 'submit';
			tf.appendChild(go);
			tf.addEventListener('submit', function (e) {
				e.preventDefault();
				self.post('transcript', { token: token, email: mail.value, language: self.cfg.language }).then(function () {
					tf.textContent = '';
					tf.appendChild(el('p', 's', self.t('transcript_sent')));
				}, function (err) { self.error(tf, err); });
			});
			this.foot.appendChild(tf);
		}
		var again = el('button', 'se', this.t('new_chat'));
		again.type = 'button';
		again.style.margin = '0 16px 8px';
		again.addEventListener('click', function () {
			self.ended = false;
			self.opened = false;
			self.after = '';
			self.seen = {};
			self.answered = false;
			self.log.textContent = '';
			self.open();
		});
		this.foot.appendChild(again);
	};

	Widget.prototype.offlineForm = function () {
		var self = this, p = this.cfg.prechat;
		var form = el('form');
		var name = this.field(form, 'name', 'required', 'text');
		var email = this.field(form, 'email', 'required', 'email');
		var phone = this.field(form, 'phone', p.phone === 'off' ? 'off' : 'optional', 'tel');
		var msg = this.field(form, 'message', 'required', 'textarea');
		msg.maxLength = this.cfg.max_message_runes;
		msg.rows = 4;
		var send = el('button', 'pr', this.t('offline_send'));
		send.type = 'submit';
		form.appendChild(send);
		this.body.appendChild(form);
		this.challenge();
		form.addEventListener('submit', function (e) {
			e.preventDefault();
			send.disabled = true;
			self.challenge().then(function (c) {
				var body = self.page();
				body.challenge = c.challenge;
				body.answer = c.answer;
				body.name = name.value;
				body.email = email.value;
				if (phone) body.phone = phone.value;
				body.text = msg.value;
				body.language = self.cfg.language;
				self.pow = null;
				return self.post('offline', body);
			}).then(function () {
				form.textContent = '';
				var done = el('p', '', self.t('offline_sent'));
				done.setAttribute('role', 'status');
				form.appendChild(done);
			}, function (err) {
				self.pow = null;
				send.disabled = false;
				self.error(form, err);
				self.challenge();
			});
		});
	};

	// call loads the call script and calls the widget's destination.
	Widget.prototype.call = function () {
		var self = this;
		if (this.inCall) return;
		this.inCall = true;
		if (this.callButton) this.callButton.disabled = true;
		var bar = this.callBar;
		bar.textContent = '';
		bar.hidden = false;
		var state = el('span', 'st', this.t('calling'));
		state.setAttribute('role', 'status');
		var mute = el('button', 'se', this.t('mute'));
		mute.type = 'button';
		mute.setAttribute('aria-pressed', 'false');
		var hang = el('button', 'pr', this.t('hang_up'));
		hang.type = 'button';
		hang.style.background = '#b3261e';
		bar.appendChild(state);
		bar.appendChild(mute);
		bar.appendChild(hang);
		var ctl = null;
		function done(key) {
			state.textContent = self.t(key);
			self.inCall = false;
			self.hangup = null;
			mute.remove();
			hang.remove();
			if (self.callButton) self.callButton.disabled = false;
		}
		this.hangup = function () { if (ctl) ctl.hangup(); else done('call_ended'); };
		hang.addEventListener('click', function () { self.hangup(); });
		mute.addEventListener('click', function () {
			var on = mute.getAttribute('aria-pressed') !== 'true';
			mute.setAttribute('aria-pressed', String(on));
			mute.textContent = on ? self.t('unmute') : self.t('mute');
			if (ctl) ctl.mute(on);
		});
		this.loadCall().then(function (lib) {
			return self.post('call', { token: self.token }).then(function (g) {
				ctl = lib.start({
					base: self.base, grant: g, name: '',
					onstate: function (s) {
						if (s === 'ringing') state.textContent = self.t('call_ringing');
						else if (s === 'connected') state.textContent = self.t('call_connected');
						else if (s === 'ended') done('call_ended');
						else if (s === 'mic_denied') done('mic_denied');
						else if (s === 'failed') done('call_failed');
					}
				});
			});
		}).catch(function (err) {
			done(err && err.code === 'widget_busy' ? 'error_busy' : 'call_failed');
		});
	};

	Widget.prototype.loadCall = function () {
		var base = this.base;
		if (window.NeoPBXWidgetCall) return Promise.resolve(window.NeoPBXWidgetCall);
		return new Promise(function (resolve, reject) {
			var s = document.createElement('script');
			s.src = base + '/widget/v1/call.js';
			s.async = true;
			s.onload = function () { window.NeoPBXWidgetCall ? resolve(window.NeoPBXWidgetCall) : reject(new Error('call')); };
			s.onerror = function () { reject(new Error('call')); };
			document.head.appendChild(s);
		});
	};

	function boot() {
		var scripts = document.querySelectorAll('script[data-neopbx-widget]');
		var started = window.__neopbxWidgets || (window.__neopbxWidgets = {});
		for (var i = 0; i < scripts.length; i++) {
			var s = scripts[i], key = s.getAttribute('data-neopbx-widget');
			if (!key || started[key] || !s.src) continue;
			started[key] = true;
			var mount = document.createElement('div');
			mount.setAttribute('data-neopbx-widget-host', '');
			document.body.appendChild(mount);
			new Widget(new URL(s.src, location.href).origin, key, mount).start().catch(function () {
				mount.remove();
			});
		}
	}

	window.NeoPBXWidget = { pickLanguage: pickLanguage, sha256: sha256, zeroBits: zeroBits, solve: solve, Widget: Widget, boot: boot };
	if (!window.__neopbxWidgetNoBoot) {
		if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
		else boot();
	}
})();
