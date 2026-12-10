/*
 * Tests of our changes to baresip (native/patches), against baresip and
 * libre directly, over the loopback. Each test fails without its patch.
 *
 *   sipcore-patches-test
 *
 * mwi-subscribe-once: an account that registered before the mwi module's
 * timer ran gets one subscription. Before the patch the timer walked the
 * list it appended to and never returned (a watchdog ends the test).
 *
 * refer-to-remote-target: an attended transfer's Refer-To names the
 * consultation call's Contact, not the address dialled. The address
 * dialled carries ";dialled=1" here, which the Contact does not.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <re.h>
#include <baresip.h>
#include "../src/testaudio.h"

static int subscribes;
static char refer_to[512];

static void log_handler(uint32_t level, const char *msg)
{
	(void)level;
	if (strstr(msg, "mwi: subscribing"))
		subscribes++;
}

static struct log logh = {LE_INIT, log_handler};

static int watchdog(void *arg)
{
	const char *name = arg;

	sys_msleep(10000);
	printf("patches: FAIL %s: the engine did not come back within 10 s\n",
	       name);
	fflush(stdout);
	exit(1);
	return 0;
}

static void stop(void *arg)
{
	(void)arg;
	re_cancel();
}

static int setup(const char *extra)
{
	char cfg[1024];
	int err;

	snprintf(cfg, sizeof(cfg),
		 "sip_listen 127.0.0.1:%d\n"
		 "sip_transports udp\n"
		 "audio_player sctest,probe\n"
		 "audio_source sctest,1700\n"
		 "audio_alert sctest,probe\n"
		 "module g711.so\n%s", 20000 + rand() % 20000, extra);
	err = libre_init();
	if (!err)
		err = conf_configure_buf((const uint8_t *)cfg, strlen(cfg));
	if (!err)
		err = baresip_init(conf_config());
	if (!err)
		err = testaudio_register();
	if (!err) {
		struct sa sa;
		sa_set_str(&sa, "127.0.0.1", 0);
		net_add_address(baresip_network(), &sa);
		err = ua_init("patches test", true, true, false);
	}
	if (!err)
		err = conf_modules();
	return err;
}

static int mwi_subscribe_once(void)
{
	struct ua *ua = NULL;
	struct tmr t;
	thrd_t wd;

	log_register_handler(&logh);
	if (setup("module mwi.so\n"))
		return printf("patches: FAIL mwi: setup\n"), 1;
	/* An account with the message lamp that registered before the
	 * module's timer ran: REGISTER_OK subscribes it once. */
	if (ua_alloc(&ua, "<sip:lamp@127.0.0.1:9>;regint=0;mwi=yes"))
		return printf("patches: FAIL mwi: account\n"), 1;
	bevent_ua_emit(BEVENT_REGISTER_OK, ua, "200 OK");
	thrd_create(&wd, watchdog, "mwi-subscribe-once");
	tmr_init(&t);
	tmr_start(&t, 300, stop, NULL);
	re_main(NULL);
	tmr_cancel(&t);
	if (subscribes != 1) {
		printf("patches: FAIL mwi-subscribe-once: %d subscriptions, "
		       "want 1\n", subscribes);
		return 1;
	}
	printf("patches: ok mwi-subscribe-once\n");
	return 0;
}

static void trace(bool tx, enum sip_transp tp, const struct sa *src,
		  const struct sa *dst, const uint8_t *pkt, size_t len,
		  void *arg)
{
	struct pl hdr;
	(void)tp;
	(void)src;
	(void)dst;
	(void)arg;

	if (!tx || len < 5 || memcmp(pkt, "REFER", 5))
		return;
	if (0 == re_regex((const char *)pkt, len, "Refer-To: [^\r\n]+", &hdr))
		re_snprintf(refer_to, sizeof(refer_to), "%r", &hdr);
}

struct step {
	struct ua *a, *b, *c;
	struct call *ab, *ac;
	int stage;
	struct tmr tmr;
	uint16_t port;
	int err;
};

/* Accepts every INVITE and answers it at once. */
static void bevent_handler(enum bevent_ev ev, struct bevent *event, void *arg)
{
	(void)arg;
	if (ev == BEVENT_SIPSESS_CONN) {
		const struct sip_msg *msg = bevent_get_msg(event);
		ua_accept(uag_find_msg(msg), msg);
		bevent_stop(event);
	}
	else if (ev == BEVENT_CALL_INCOMING) {
		struct call *call = bevent_get_call(event);
		ua_answer(call_get_ua(call), call, VIDMODE_OFF);
	}
}

static void step(void *arg)
{
	struct step *s = arg;
	char uri[128];

	switch (s->stage++) {
	case 0:
		re_snprintf(uri, sizeof(uri), "sip:b@127.0.0.1:%u", s->port);
		s->err = ua_connect(s->a, &s->ab, NULL, uri, VIDMODE_OFF);
		break;
	case 1:
		call_hold(s->ab, true);
		re_snprintf(uri, sizeof(uri), "sip:c@127.0.0.1:%u;dialled=1",
			    s->port);
		s->err = ua_connect(s->a, &s->ac, NULL, uri, VIDMODE_OFF);
		break;
	case 2:
		s->err = call_replace_transfer(s->ab, s->ac);
		break;
	default:
		re_cancel();
		return;
	}
	if (s->err) {
		re_cancel();
		return;
	}
	tmr_start(&s->tmr, 800, step, s);
}

static int refer_to_remote_target(void)
{
	struct step s;
	struct sa laddr;
	thrd_t wd;

	memset(&s, 0, sizeof(s));
	if (setup(""))
		return printf("patches: FAIL refer: setup\n"), 1;
	bevent_register(bevent_handler, NULL);
	sip_set_trace_handler(uag_sip(), trace);
	if (ua_alloc(&s.a, "<sip:a@127.0.0.1>;regint=0") ||
	    ua_alloc(&s.b, "<sip:b@127.0.0.1>;regint=0") ||
	    ua_alloc(&s.c, "<sip:c@127.0.0.1>;regint=0"))
		return printf("patches: FAIL refer: accounts\n"), 1;
	if (sip_transp_laddr(uag_sip(), &laddr, SIP_TRANSP_UDP, NULL))
		return printf("patches: FAIL refer: no UDP address\n"), 1;
	s.port = sa_port(&laddr);
	thrd_create(&wd, watchdog, "refer-to-remote-target");
	tmr_init(&s.tmr);
	tmr_start(&s.tmr, 0, step, &s);
	re_main(NULL);
	tmr_cancel(&s.tmr);
	if (s.err) {
		printf("patches: FAIL refer-to-remote-target: step %d: %d\n",
		       s.stage, s.err);
		return 1;
	}
	if (!refer_to[0]) {
		printf("patches: FAIL refer-to-remote-target: no REFER sent\n");
		return 1;
	}
	if (strstr(refer_to, "dialled=1") || !strstr(refer_to, "Replaces=")) {
		printf("patches: FAIL refer-to-remote-target: %s\n", refer_to);
		return 1;
	}
	printf("patches: ok refer-to-remote-target (%s)\n", refer_to);
	return 0;
}

int main(int argc, char *argv[])
{
	srand((unsigned)time(NULL));
	/* Each test needs a fresh process: libre and baresip keep state. */
	if (argc > 1 && !strcmp(argv[1], "mwi"))
		return mwi_subscribe_once();
	if (argc > 1 && !strcmp(argv[1], "refer"))
		return refer_to_remote_target();
	printf("usage: sipcore-patches-test mwi|refer\n");
	return 2;
}
