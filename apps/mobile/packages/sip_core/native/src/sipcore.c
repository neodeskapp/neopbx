/*
 * sipcore: engine thread, commands and events. See include/sipcore.h.
 *
 * Commands (one line each; account ids are the caller's own names, a call
 * is named by its handle "<account id>:<SIP Call-ID>" from the events):
 *
 *   account <id> <baresip account line>   add and register an account
 *   unregister <id>                       remove an account
 *   dial <id> <uri>                       place a call from an account
 *   answer <call> | decline <call> | hangup <call>
 *   hold <call> | resume <call>
 *   dtmf <call> <keys>                    RFC 4733 (or what the account says)
 *   transfer <call> <uri>                 blind transfer (REFER)
 *   attended <call> <consult-call>        REFER with Replaces
 *   conference <on|off>                   local mix of every call
 *   blf <id> <uri>                        SUBSCRIBE to dialog events
 *   tone <hz> | hears                     the test audio (testaudio.c)
 *   calls                                 list the calls with codec, SRTP
 *   trace <on|off>                        SIP messages to standard error
 *   selfsigned                            a throwaway TLS listener certificate
 *   ping                                  answers "pong"
 *
 * Every event is a JSON object with "type"; baresip's own events carry its
 * fields (call id, peer, direction, param) and "account" with our id.
 */
#include <string.h>
#include <stdlib.h>
#include <re.h>
#include <baresip.h>
#include "sipcore.h"
#include "testaudio.h"

#define SIPCORE_VERSION "0.1.0"

enum { CMD_LINE = 1, CMD_STOP = 2 };

struct account_ref {
	struct le le;
	char *id;
	struct ua *ua;
};

struct blf {
	struct le le;
	struct sipsub *sub;
	struct ua *ua;
	char *id;
	char *target;
};

struct dtmf_job {
	struct le le;
	struct tmr tmr;
	char *callid;
	char *keys;
	size_t pos;
	bool down;
};

static struct {
	thrd_t thread;
	mtx_t lock;
	cnd_t cond;
	bool ready;
	bool running;
	int err;
	char *config;
	sipcore_event_cb cb;
	void *arg;
	struct mqueue *mq;
	struct list accounts;
	struct list blfs;
	struct list dtmfs;
} g;

static char version[96];

/* Every event is kept for sipcore_wait (the self-test and tests). */
#define LOG_MAX 20000
static struct {
	mtx_t lock;
	char **v;
	unsigned n;
	bool init;
	sipcore_notify_cb notify;
} evlog;


static void deliver(const char *json)
{
	if (evlog.init) {
		int index = -1;
		sipcore_notify_cb notify;
		mtx_lock(&evlog.lock);
		if (evlog.n < LOG_MAX) {
			char *copy = malloc(strlen(json) + 1);
			if (copy) {
				strcpy(copy, json);
				index = (int)evlog.n;
				evlog.v[evlog.n++] = copy;
			}
		}
		notify = evlog.notify;
		mtx_unlock(&evlog.lock);
		if (notify && index >= 0)
			notify(index);
	}
	if (g.cb)
		g.cb(json, g.arg);
}


/* baresip's log goes to standard error, never between the events. */
static void log_handler(uint32_t level, const char *msg)
{
	(void)level;
	(void)re_fprintf(stderr, "%s", msg);
}

static struct log logh = {LE_INIT, log_handler};


static void emitf(const char *fmt, ...)
{
	char *s = NULL;
	va_list ap;
	int err;

	va_start(ap, fmt);
	err = re_vsdprintf(&s, fmt, ap);
	va_end(ap);
	if (err)
		return;
	deliver(s);
	mem_deref(s);
}


static void emit_error(const char *cmd, int err, const char *what)
{
	emitf("{\"type\":\"error\",\"command\":\"%s\",\"error\":%d,"
	      "\"message\":\"%s\"}", cmd, err, what ? what : "");
}


static struct account_ref *account_by_id(const char *id)
{
	struct le *le;

	for (le = g.accounts.head; le; le = le->next) {
		struct account_ref *a = le->data;
		if (0 == str_cmp(a->id, id))
			return a;
	}
	return NULL;
}


static const char *account_id(const struct ua *ua)
{
	struct le *le;

	for (le = g.accounts.head; le; le = le->next) {
		struct account_ref *a = le->data;
		if (a->ua == ua)
			return a->id;
	}
	return "";
}


/* A call's handle is "<account id>:<SIP Call-ID>": both ends of a call
 * the engine makes to itself share the Call-ID. */
static const char *handle(const struct call *call)
{
	static char buf[256];

	re_snprintf(buf, sizeof(buf), "%s:%s", account_id(call_get_ua(call)),
		    call_id(call));
	return buf;
}


static void account_destructor(void *arg)
{
	struct account_ref *a = arg;

	list_unlink(&a->le);
	mem_deref(a->id);
}


static void blf_destructor(void *arg)
{
	struct blf *b = arg;

	list_unlink(&b->le);
	mem_deref(b->sub);
	mem_deref(b->id);
	mem_deref(b->target);
}


static void dtmf_destructor(void *arg)
{
	struct dtmf_job *j = arg;

	tmr_cancel(&j->tmr);
	list_unlink(&j->le);
	mem_deref(j->callid);
	mem_deref(j->keys);
}


static void bevent_handler(enum bevent_ev ev, struct bevent *event, void *arg)
{
	struct odict *od = NULL;
	struct ua *ua = bevent_get_ua(event);
	struct call *call = bevent_get_call(event);
	char *json = NULL;
	(void)arg;

	switch (ev) {
	case BEVENT_VU_TX:
	case BEVENT_VU_RX:
	case BEVENT_MODULE:
		return;
	case BEVENT_SIPSESS_CONN: {
		/* A new INVITE: the account it is for takes it, and it rings
		 * (CALL_INCOMING follows). A second one is call waiting. */
		const struct sip_msg *msg = bevent_get_msg(event);
		struct ua *mua = uag_find_msg(msg);
		if (!mua || ua_accept(mua, msg)) {
			(void)sip_treply(NULL, uag_sip(), msg, 480,
					 "Temporarily Unavailable");
		}
		bevent_stop(event);
		return;
	}
	case BEVENT_CALL_TRANSFER: {
		/* The far side transfers this call (REFER): call the target
		 * and report the result to the transferrer. */
		struct call *call2 = NULL;
		struct pl target;
		int err;
		pl_set_str(&target, bevent_get_text(event));
		err = ua_call_alloc(&call2, call_get_ua(call), VIDMODE_OFF,
				    NULL, call, call_localuri(call), true);
		if (!err)
			err = call_connect(call2, &target);
		if (err)
			(void)call_notify_sipfrag(call, 500, "Call Error");
		break;
	}
	default:
		break;
	}
	if (odict_alloc(&od, 16))
		return;
	(void)bevent_odict_encode(od, event);
	if (!ua && call)
		ua = call_get_ua(call);
	if (ua)
		(void)odict_entry_add(od, "account", ODICT_STRING,
				      account_id(ua));
	if (call) {
		(void)odict_entry_add(od, "call", ODICT_STRING,
				      handle(call));
		(void)odict_entry_add(od, "onhold", ODICT_BOOL,
				      call_is_onhold(call));
	}
	if (0 == re_sdprintf(&json, "%H", json_encode_odict, od))
		deliver(json);
	mem_deref(json);
	mem_deref(od);
}


static struct call *find_call(const char *h)
{
	const char *slash = strchr(h, ':');
	struct account_ref *a;
	char id[64];
	struct le *le;

	if (!slash || (size_t)(slash - h) >= sizeof(id))
		return NULL;
	memcpy(id, h, (size_t)(slash - h));
	id[slash - h] = '\0';
	a = account_by_id(id);
	if (!a)
		return NULL;
	for (le = list_head(ua_calls(a->ua)); le; le = le->next) {
		if (0 == str_cmp(call_id(le->data), slash + 1))
			return le->data;
	}
	return NULL;
}


/* DTMF: each key is held for 100 ms, then 60 ms of pause, as a desk
 * phone sends it. */
static void dtmf_step(void *arg)
{
	struct dtmf_job *j = arg;
	struct call *call = find_call(j->callid);

	if (!call) {
		mem_deref(j);
		return;
	}
	if (j->down) {
		(void)call_send_digit(call, KEYCODE_REL);
		j->down = false;
		j->pos++;
		if (!j->keys[j->pos]) {
			emitf("{\"type\":\"dtmf_sent\",\"call\":\"%s\","
			      "\"keys\":\"%s\"}", j->callid, j->keys);
			mem_deref(j);
			return;
		}
		tmr_start(&j->tmr, 60, dtmf_step, j);
		return;
	}
	(void)call_send_digit(call, j->keys[j->pos]);
	j->down = true;
	tmr_start(&j->tmr, 100, dtmf_step, j);
}


static int blf_auth(char **username, char **password, const char *realm,
		    void *arg)
{
	return account_auth(arg, username, password, realm);
}


static void blf_notify(struct sip *sip, const struct sip_msg *msg, void *arg)
{
	struct blf *b = arg;
	struct odict *od = NULL;
	char *json = NULL;
	char *body = NULL;

	(void)sip_treply(NULL, sip, msg, 200, "OK");
	if (mbuf_get_left(msg->mb))
		(void)re_sdprintf(&body, "%b", mbuf_buf(msg->mb),
				  mbuf_get_left(msg->mb));
	if (odict_alloc(&od, 8))
		goto out;
	(void)odict_entry_add(od, "type", ODICT_STRING, "blf_notify");
	(void)odict_entry_add(od, "account", ODICT_STRING, b->id);
	(void)odict_entry_add(od, "target", ODICT_STRING, b->target);
	(void)odict_entry_add(od, "body", ODICT_STRING, body ? body : "");
	if (0 == re_sdprintf(&json, "%H", json_encode_odict, od))
		deliver(json);
 out:
	mem_deref(json);
	mem_deref(od);
	mem_deref(body);
}


static void blf_close(int err, const struct sip_msg *msg,
		      const struct sipevent_substate *substate, void *arg)
{
	struct blf *b = arg;
	(void)substate;

	emitf("{\"type\":\"blf_closed\",\"account\":\"%s\",\"target\":\"%s\","
	      "\"error\":%d,\"status\":%u}", b->id, b->target, err,
	      msg ? msg->scode : 0);
	mem_deref(b);
}


static int cmd_blf(struct account_ref *a, const char *target)
{
	const char *routev[1];
	struct account *acc = ua_account(a->ua);
	struct blf *b;
	int err;

	b = mem_zalloc(sizeof(*b), blf_destructor);
	if (!b)
		return ENOMEM;
	b->ua = a->ua;
	err  = str_dup(&b->id, a->id);
	err |= str_dup(&b->target, target);
	if (err)
		goto out;
	routev[0] = ua_outbound(a->ua);
	err = sipevent_subscribe(&b->sub, uag_sipevent_sock(), target, NULL,
				 account_aor(acc), "dialog", NULL, 600,
				 ua_cuser(a->ua), routev, routev[0] ? 1 : 0,
				 blf_auth, acc, true, NULL, blf_notify,
				 blf_close, b,
				 "Accept: application/dialog-info+xml\r\n");
	if (err)
		goto out;
	list_append(&g.blfs, &b->le, b);
	return 0;
 out:
	mem_deref(b);
	return err;
}


/* A local conference: every call is taken off hold and the mixminus
 * filter sends each far side the local audio mixed with the others'. */
static int conference(bool on)
{
	struct le *le, *cle;
	int n = 0;

	for (le = list_head(uag_list()); le; le = le->next) {
		for (cle = list_head(ua_calls(le->data)); cle;
		     cle = cle->next) {
			struct call *c = cle->data;
			if (on && call_is_onhold(c))
				(void)call_hold(c, false);
			audio_set_conference(call_audio(c), on);
			n++;
		}
	}
	emitf("{\"type\":\"conference\",\"on\":%s,\"calls\":%d}",
	      on ? "true" : "false", n);
	return 0;
}


static void emit_calls(void)
{
	struct le *le;
	char *s = NULL;
	struct mbuf *mb = mbuf_alloc(256);
	bool first = true;

	if (!mb)
		return;
	(void)mbuf_printf(mb, "{\"type\":\"calls\",\"calls\":[");
	for (le = list_head(uag_list()); le; le = le->next) {
		struct ua *ua = le->data;
		struct le *cle;
		for (cle = list_head(ua_calls(ua)); cle; cle = cle->next) {
			struct call *c = cle->data;
			struct audio *au = call_audio(c);
			const struct aucodec *ac = au ? audio_codec(au, true)
				: NULL;
			bool secure = au && stream_is_secure(audio_strm(au));
			(void)mbuf_printf(mb, "%s{\"call\":\"%s\","
					  "\"account\":\"%s\","
					  "\"state\":\"%s\",\"onhold\":%s,"
					  "\"codec\":\"%s\",\"srate\":%u,"
					  "\"secure\":%s}",
					  first ? "" : ",",
					  handle(c), account_id(ua),
					  call_statename(c),
					  call_is_onhold(c) ? "true" : "false",
					  ac ? ac->name : "",
					  ac ? ac->srate : 0,
					  secure ? "true" : "false");
			first = false;
		}
	}
	(void)mbuf_printf(mb, "]}");
	mb->pos = 0;
	if (0 == mbuf_strdup(mb, &s, mb->end))
		deliver(s);
	mem_deref(s);
	mem_deref(mb);
}


static void run_command(char *line)
{
	char *argv[3] = {NULL, NULL, NULL};
	int argc = 0;
	char *p = line;
	struct account_ref *a;
	struct call *call;
	int err = 0;

	/* The first two words split off; the rest is one argument. */
	while (*p == ' ')
		p++;
	while (*p && argc < 3) {
		argv[argc++] = p;
		if (argc == 3)
			break;
		while (*p && *p != ' ')
			p++;
		if (!*p)
			break;
		*p++ = '\0';
		while (*p == ' ')
			p++;
	}
	if (!argc)
		return;

#define NEED(n) if (argc < (n)) { emit_error(argv[0], EINVAL, "arguments"); return; }
#define CALL(i) call = find_call(argv[i]); \
	if (!call) { emit_error(argv[0], ENOENT, "no such call"); return; }

	if (0 == str_cmp(argv[0], "ping")) {
		emitf("{\"type\":\"pong\"}");
	}
	else if (0 == str_cmp(argv[0], "account")) {
		struct ua *ua = NULL;
		NEED(3);
		if (account_by_id(argv[1])) {
			emit_error(argv[0], EALREADY, "account exists");
			return;
		}
		err = ua_alloc(&ua, argv[2]);
		if (err) {
			emit_error(argv[0], err, "account line");
			return;
		}
		a = mem_zalloc(sizeof(*a), account_destructor);
		if (!a || str_dup(&a->id, argv[1])) {
			mem_deref(a);
			emit_error(argv[0], ENOMEM, "");
			return;
		}
		a->ua = ua;
		list_append(&g.accounts, &a->le, a);
		emitf("{\"type\":\"account_added\",\"account\":\"%s\","
		      "\"aor\":\"%s\"}", a->id, account_aor(ua_account(ua)));
		if (account_regint(ua_account(ua)))
			err = ua_register(ua);
	}
	else if (0 == str_cmp(argv[0], "unregister")) {
		NEED(2);
		a = account_by_id(argv[1]);
		if (!a) {
			emit_error(argv[0], ENOENT, "no such account");
			return;
		}
		ua_unregister(a->ua);
		mem_deref(a->ua);
		mem_deref(a);
	}
	else if (0 == str_cmp(argv[0], "dial")) {
		NEED(3);
		a = account_by_id(argv[1]);
		if (!a) {
			emit_error(argv[0], ENOENT, "no such account");
			return;
		}
		err = ua_connect(a->ua, &call, NULL, argv[2], VIDMODE_OFF);
		if (!err)
			emitf("{\"type\":\"dialing\",\"account\":\"%s\","
			      "\"call\":\"%s\",\"peer\":\"%s\"}", a->id,
			      handle(call), argv[2]);
	}
	else if (0 == str_cmp(argv[0], "answer")) {
		NEED(2);
		CALL(1);
		err = ua_answer(call_get_ua(call), call, VIDMODE_OFF);
	}
	else if (0 == str_cmp(argv[0], "decline")) {
		NEED(2);
		CALL(1);
		ua_hangup(call_get_ua(call), call, 486, "Busy Here");
	}
	else if (0 == str_cmp(argv[0], "hangup")) {
		NEED(2);
		CALL(1);
		ua_hangup(call_get_ua(call), call, 0, NULL);
	}
	else if (0 == str_cmp(argv[0], "hold") ||
		 0 == str_cmp(argv[0], "resume")) {
		NEED(2);
		CALL(1);
		err = call_hold(call, 0 == str_cmp(argv[0], "hold"));
		if (!err)
			emitf("{\"type\":\"%s\",\"call\":\"%s\"}",
			      0 == str_cmp(argv[0], "hold") ? "held" :
			      "resumed", handle(call));
	}
	else if (0 == str_cmp(argv[0], "dtmf")) {
		struct dtmf_job *j;
		NEED(3);
		CALL(1);
		j = mem_zalloc(sizeof(*j), dtmf_destructor);
		if (!j || str_dup(&j->callid, argv[1]) ||
		    str_dup(&j->keys, argv[2])) {
			mem_deref(j);
			emit_error(argv[0], ENOMEM, "");
			return;
		}
		list_append(&g.dtmfs, &j->le, j);
		tmr_start(&j->tmr, 0, dtmf_step, j);
	}
	else if (0 == str_cmp(argv[0], "transfer")) {
		NEED(3);
		CALL(1);
		err = call_transfer(call, argv[2]);
	}
	else if (0 == str_cmp(argv[0], "attended")) {
		struct call *consult;
		NEED(3);
		CALL(1);
		consult = find_call(argv[2]);
		if (!consult) {
			emit_error(argv[0], ENOENT, "no such consult call");
			return;
		}
		err = call_replace_transfer(call, consult);
	}
	else if (0 == str_cmp(argv[0], "conference")) {
		NEED(2);
		err = conference(0 == str_cmp(argv[1], "on"));
	}
	else if (0 == str_cmp(argv[0], "blf")) {
		NEED(3);
		a = account_by_id(argv[1]);
		if (!a) {
			emit_error(argv[0], ENOENT, "no such account");
			return;
		}
		err = cmd_blf(a, argv[2]);
	}
	else if (0 == str_cmp(argv[0], "tone")) {
		NEED(2);
		testaudio_set_tone(atoi(argv[1]));
		emitf("{\"type\":\"tone\",\"hz\":%d}", atoi(argv[1]));
	}
	else if (0 == str_cmp(argv[0], "hears")) {
		char *s = NULL;
		if (0 == re_sdprintf(&s, "%H", testaudio_hears_json, NULL))
			deliver(s);
		mem_deref(s);
	}
	else if (0 == str_cmp(argv[0], "selfsigned")) {
		/* A throwaway certificate for the TLS listener, for the
		 * self-test's calls to itself. */
		err = tls_set_selfsigned_ec(uag_tls(), "sipcore self-test",
					    "prime256v1");
		if (!err)
			emitf("{\"type\":\"selfsigned\"}");
	}
	else if (0 == str_cmp(argv[0], "trace")) {
		NEED(2);
		uag_enable_sip_trace(0 == str_cmp(argv[1], "on"));
		emitf("{\"type\":\"trace\",\"on\":%s}",
		      0 == str_cmp(argv[1], "on") ? "true" : "false");
	}
	else if (0 == str_cmp(argv[0], "calls")) {
		emit_calls();
	}
	else {
		emit_error(argv[0], ENOTSUP, "unknown command");
		return;
	}
	if (err)
		emit_error(argv[0], err, "");
#undef NEED
#undef CALL
}


static void mq_handler(int id, void *data, void *arg)
{
	(void)arg;

	if (id == CMD_LINE)
		run_command(data);
	else if (id == CMD_STOP) {
		ua_stop_all(false);
		/* ua_stop_all waits for unregistering; the exit handler
		 * cancels the loop. Give up after 3 seconds. */
	}
	mem_deref(data);
}


static void exit_handler(void *arg)
{
	(void)arg;
	re_cancel();
}


static void ready(int err)
{
	mtx_lock(&g.lock);
	g.err = err;
	g.ready = true;
	cnd_signal(&g.cond);
	mtx_unlock(&g.lock);
}


static const char default_config[] =
	"sip_transports udp,tcp,tls\n"
	"sip_verify_server yes\n"
	"audio_player sctest,probe\n"
	"audio_source sctest,tone\n"
	"audio_alert sctest,probe\n"
	"audio_txmode thread\n"
	"module g711.so\n"
	"module libg722.so\n"
	"module opus.so\n"
	"module srtp.so\n"
	"module dtls_srtp.so\n"
	"module stun.so\n"
	"module turn.so\n"
	"module ice.so\n"
	"module mwi.so\n"
	"module mixminus.so\n";


static int engine_thread(void *arg)
{
	const char *cfg = g.config ? g.config : default_config;
	int err;
	(void)arg;

	err = libre_init();
	if (err)
		goto out0;
	log_enable_stdout(false);
	log_enable_timestamps(true);
	log_register_handler(&logh);
	err = conf_configure_buf((const uint8_t *)cfg, strlen(cfg));
	if (err)
		goto out1;
	err = re_thread_async_init(4);
	if (err)
		goto out1;
	err = baresip_init(conf_config());
	if (err)
		goto out2;
	err = testaudio_register();
	if (err)
		goto out3;
	/* "sipcore_loopback yes": SIP on 127.0.0.1, which baresip leaves out
	 * otherwise. Only the self-test calls itself there. */
	{
		bool loop = false;
		struct sa sa;
		(void)conf_get_bool(conf_cur(), "sipcore_loopback", &loop);
		if (loop && 0 == sa_set_str(&sa, "127.0.0.1", 0))
			(void)net_add_address(baresip_network(), &sa);
	}
	err = ua_init("NeoPBX sipcore/" SIPCORE_VERSION, true, true, true);
	if (err)
		goto out3;
	uag_set_exit_handler(exit_handler, NULL);
	err = bevent_register(bevent_handler, NULL);
	if (err)
		goto out4;
	err = conf_modules();
	if (err)
		goto out5;
	err = mqueue_alloc(&g.mq, mq_handler, NULL);
	if (err)
		goto out5;

	ready(0);
	(void)re_main(NULL);

	list_flush(&g.dtmfs);
	list_flush(&g.blfs);
	g.mq = mem_deref(g.mq);
 out5:
	bevent_unregister(bevent_handler);
 out4:
	ua_stop_all(true);
	list_flush(&g.accounts);
	ua_close();
	module_app_unload();
 out3:
	testaudio_unregister();
	conf_close();
	baresip_close();
	mod_close();
 out2:
	re_thread_async_close();
 out1:
	log_unregister_handler(&logh);
	libre_close();
 out0:
	if (err)
		ready(err);
	return err;
}


int sipcore_start(const char *config, sipcore_event_cb cb, void *arg)
{
	int err;

	if (g.running)
		return EALREADY;
	memset(&g, 0, sizeof(g));
	g.cb = cb;
	g.arg = arg;
	if (config) {
		g.config = malloc(strlen(config) + 1);
		if (!g.config)
			return ENOMEM;
		strcpy(g.config, config);
	}
	mtx_init(&g.lock, mtx_plain);
	cnd_init(&g.cond);
	if (!evlog.init) {
		evlog.v = calloc(LOG_MAX, sizeof(char *));
		if (!evlog.v)
			return ENOMEM;
		mtx_init(&evlog.lock, mtx_plain);
		evlog.init = true;
	}
	if (thrd_create(&g.thread, engine_thread, NULL) != thrd_success)
		return EAGAIN;
	mtx_lock(&g.lock);
	while (!g.ready)
		cnd_wait(&g.cond, &g.lock);
	err = g.err;
	mtx_unlock(&g.lock);
	if (err) {
		thrd_join(g.thread, NULL);
		free(g.config);
		g.config = NULL;
		return err;
	}
	g.running = true;
	return 0;
}


int sipcore_command(const char *line)
{
	char *copy;
	size_t n;
	int err;

	if (!g.running || !line)
		return EINVAL;
	n = strlen(line);
	while (n && (line[n - 1] == '\n' || line[n - 1] == '\r'))
		n--;
	/* Freed by mq_handler on the engine thread (mem_deref). */
	copy = mem_alloc(n + 1, NULL);
	if (!copy)
		return ENOMEM;
	memcpy(copy, line, n);
	copy[n] = '\0';
	err = mqueue_push(g.mq, CMD_LINE, copy);
	if (err)
		mem_deref(copy);
	return err;
}


void sipcore_stop(void)
{
	if (!g.running)
		return;
	(void)mqueue_push(g.mq, CMD_STOP, NULL);
	thrd_join(g.thread, NULL);
	g.running = false;
	free(g.config);
	g.config = NULL;
}


void sipcore_set_notify(sipcore_notify_cb cb)
{
	if (!evlog.init)
		return;
	mtx_lock(&evlog.lock);
	evlog.notify = cb;
	mtx_unlock(&evlog.lock);
}


int sipcore_event(unsigned index, char *out, size_t outsz)
{
	int n = -1;

	if (!evlog.init || !out || !outsz)
		return -1;
	mtx_lock(&evlog.lock);
	if (index < evlog.n) {
		n = (int)strlen(evlog.v[index]);
		str_ncpy(out, evlog.v[index], outsz);
	}
	mtx_unlock(&evlog.lock);
	return n;
}


unsigned sipcore_mark(void)
{
	unsigned n;

	if (!evlog.init)
		return 0;
	mtx_lock(&evlog.lock);
	n = evlog.n;
	mtx_unlock(&evlog.lock);
	return n;
}


int sipcore_wait(unsigned from, const char *a, const char *b,
		 int timeout_ms, char *out, size_t outsz)
{
	uint64_t until = tmr_jiffies() + (uint64_t)timeout_ms;
	unsigned i = from;
	int found = -1;

	if (!evlog.init)
		return -1;
	mtx_lock(&evlog.lock);
	for (;;) {
		for (; i < evlog.n; i++) {
			const char *e = evlog.v[i];
			if ((!a || strstr(e, a)) && (!b || strstr(e, b))) {
				found = (int)i;
				if (out && outsz)
					str_ncpy(out, e, outsz);
				break;
			}
		}
		if (found >= 0)
			break;
		uint64_t now = tmr_jiffies();
		if (now >= until)
			break;
		/* A short sleep instead of a timed wait: timespec_get is not
		 * on every system the engine runs on (Android before 29). */
		mtx_unlock(&evlog.lock);
		sys_msleep(10);
		mtx_lock(&evlog.lock);
	}
	mtx_unlock(&evlog.lock);
	return found;
}


const char *sipcore_version(void)
{
	if (!version[0])
		re_snprintf(version, sizeof(version),
			    "sipcore " SIPCORE_VERSION " baresip %s libre %s",
			    baresip_version(), sys_libre_version_get());
	return version;
}
