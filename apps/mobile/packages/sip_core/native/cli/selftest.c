/*
 * The engine's self-test: two accounts in one engine call each other over
 * the loopback, each playing its own tone into the call and measuring what
 * it hears, the way the phone farm does. It needs no server and no network
 * besides 127.0.0.1, so it runs wherever the engine is built: on the
 * desktops, in the Android emulator (adb shell) and in the iOS simulator
 * (simctl spawn). The calls against NeoPBX's Asterisk are in
 * neopbx-server/calls/sipcore.
 *
 *   sipcore-cli --selftest <udp|tcp|tls> <PCMU|PCMA|G722|opus> [srtp]
 *
 * Exit status 0 when every step passed.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "sipcore.h"

#ifdef _WIN32
#include <windows.h>
#include <process.h>
static void pause_ms(int ms) { Sleep(ms); }
static int pid(void) { return _getpid(); }
#else
#include <unistd.h>
static void pause_ms(int ms) { usleep((useconds_t)ms * 1000); }
static int pid(void) { return (int)getpid(); }
#endif

#define TONE_A 1700
#define TONE_B 1900
#define WAIT_MS 10000

static int verbose;

static void on_event(const char *json, void *arg)
{
	(void)arg;
	if (verbose) {
		fputs(json, stdout);
		fputc('\n', stdout);
		fflush(stdout);
	}
}

/* The string value of "key" in a JSON line, into out. */
static int jstr(const char *json, const char *key, char *out, size_t sz)
{
	char pat[64];
	const char *p, *e;

	snprintf(pat, sizeof(pat), "\"%s\":\"", key);
	p = strstr(json, pat);
	if (!p)
		return -1;
	p += strlen(pat);
	e = strchr(p, '"');
	if (!e || (size_t)(e - p) >= sz)
		return -1;
	memcpy(out, p, (size_t)(e - p));
	out[e - p] = '\0';
	return 0;
}

/* A number after "key": inside the object that starts at obj. */
static double jnum(const char *obj, const char *key)
{
	char pat[64];
	const char *p;

	snprintf(pat, sizeof(pat), "\"%s\":", key);
	p = strstr(obj, pat);
	return p ? atof(p + strlen(pat)) : -1;
}

static int failed(const char *step, const char *detail)
{
	printf("selftest: FAIL %s%s%s\n", step, detail ? ": " : "",
	       detail ? detail : "");
	return 1;
}

static int command(const char *line)
{
	if (verbose)
		printf("> %s\n", line);
	return sipcore_command(line);
}

/* Waits for an event with both strings after mark; out gets it. */
static int await(unsigned mark, const char *a, const char *b, char *out,
		 size_t sz)
{
	return sipcore_wait(mark, a, b, WAIT_MS, out, sz) >= 0 ? 0 : -1;
}

/* Whether the probe of device dev hears only hz: at least 80 % of every
 * block of the last 200 ms at hz, no other table tone above 5 %. */
static int hears_only(const char *report, const char *dev, int hz)
{
	static const int tones[] = {1550, 1700, 1900, 2000, 2200, 2500, 2700,
				    2800};
	char pat[64], key[16];
	const char *obj, *tsec, *msec;
	size_t i;

	snprintf(pat, sizeof(pat), "\"device\":\"%s\"", dev);
	obj = strstr(report, pat);
	if (!obj)
		return 0;
	if (jnum(obj, "blocks") < 8 || jnum(obj, "age_ms") > 100)
		return 0;
	tsec = strstr(obj, "\"tones\":{");
	msec = strstr(obj, "\"max\":{");
	if (!tsec || !msec)
		return 0;
	snprintf(key, sizeof(key), "%d", hz);
	if (jnum(tsec, key) < 0.8)
		return 0;
	for (i = 0; i < sizeof(tones) / sizeof(tones[0]); i++) {
		if (tones[i] == hz)
			continue;
		snprintf(key, sizeof(key), "%d", tones[i]);
		if (jnum(msec, key) > 0.05)
			return 0;
	}
	return 1;
}

static int both_hear(char *report, size_t sz)
{
	int i;

	for (i = 0; i < WAIT_MS / 100; i++) {
		unsigned m = sipcore_mark();
		command("hears");
		if (await(m, "\"type\":\"hears\"", NULL, report, sz))
			return -1;
		if (hears_only(report, "a", TONE_B) &&
		    hears_only(report, "b", TONE_A))
			return 0;
		pause_ms(100);
	}
	return -1;
}

int selftest(int argc, char *argv[])
{
	static char ev[16384];
	char config[2048], line[1024], acall[128], bcall[128], want[32];
	const char *transport, *codec, *menc = "";
	int port, tport, i;
	unsigned m;
	int err;

	if (argc < 2)
		return failed("arguments", "<udp|tcp|tls> <codec> [srtp]");
	transport = argv[0];
	codec = argv[1];
	if (argc > 2 && 0 == strcmp(argv[2], "srtp"))
		menc = ";mediaenc=srtp-mand";
	verbose = getenv("SIPCORE_VERBOSE") != NULL;

	srand((unsigned)time(NULL) ^ (unsigned)pid());
	port = 20000 + rand() % 20000;
	tport = 0 == strcmp(transport, "tls") ? port + 1 : port;
	snprintf(config, sizeof(config),
		 "sip_listen 127.0.0.1:%d\n"
		 "sipcore_loopback yes\n"
		 "sip_transports udp,tcp,tls\n"
		 "sip_verify_server no\n"
		 "audio_player sctest,probe\n"
		 "audio_source sctest,tone\n"
		 "audio_alert sctest,probe\n"
		 "audio_txmode thread\n"
		 "module g711.so\nmodule libg722.so\nmodule opus.so\n"
		 "module srtp.so\nmodule dtls_srtp.so\nmodule stun.so\n"
		 "module turn.so\nmodule ice.so\nmodule mwi.so\n"
		 "module mixminus.so\n", port);
	err = sipcore_start(config, on_event, NULL);
	if (err) {
		snprintf(line, sizeof(line), "error %d", err);
		return failed("start", line);
	}
	printf("selftest: %s, %s over %s%s, port %d\n", sipcore_version(),
	       codec, transport, *menc ? " with SRTP" : "", tport);

	m = sipcore_mark();
	command("selfsigned");
	if (await(m, "\"type\":\"selfsigned\"", NULL, ev, sizeof(ev)))
		return failed("certificate", NULL);

	for (i = 0; i < 2; i++) {
		const char *id = i ? "b" : "a";
		m = sipcore_mark();
		snprintf(line, sizeof(line),
			 "account %s <sip:%s@127.0.0.1;transport=%s>;regint=0;"
			 "audio_source=sctest,%d;audio_player=sctest,%s;"
			 "audio_codecs=%s%s", id, id, transport,
			 i ? TONE_B : TONE_A, id,
			 0 == strcmp(codec, "opus") ? "opus/48000/2" :
			 0 == strcmp(codec, "G722") ? "G722/16000/1" : codec,
			 menc);
		command(line);
		if (await(m, "account_added", NULL, ev, sizeof(ev)))
			return failed("account", id);
	}

	/* a calls b; b rings and answers. */
	m = sipcore_mark();
	snprintf(line, sizeof(line), "dial a sip:b@127.0.0.1:%d;transport=%s",
		 tport, transport);
	command(line);
	if (await(m, "\"type\":\"dialing\"", NULL, ev, sizeof(ev)) ||
	    jstr(ev, "call", acall, sizeof(acall)))
		return failed("dial", NULL);
	if (await(m, "CALL_INCOMING", "\"account\":\"b\"", ev, sizeof(ev)) ||
	    jstr(ev, "call", bcall, sizeof(bcall)))
		return failed("incoming call", NULL);
	snprintf(line, sizeof(line), "answer %s", bcall);
	command(line);
	if (await(m, "CALL_ESTABLISHED", "\"account\":\"a\"", ev, sizeof(ev)))
		return failed("answer", "a");
	if (await(m, "CALL_ESTABLISHED", "\"account\":\"b\"", ev, sizeof(ev)))
		return failed("answer", "b");
	printf("selftest: call established\n");

	/* Audio both ways, each side only the other's tone. */
	if (both_hear(ev, sizeof(ev)))
		return failed("audio both ways", ev);
	printf("selftest: audio both ways\n");

	/* The codec and the media encryption both sides agreed on. */
	m = sipcore_mark();
	command("calls");
	if (await(m, "\"type\":\"calls\"", NULL, ev, sizeof(ev)))
		return failed("calls", NULL);
	snprintf(want, sizeof(want), "\"codec\":\"%s\"", codec);
	if (!strstr(ev, want))
		return failed("codec", ev);
	if (*menc && strstr(ev, "\"secure\":false"))
		return failed("srtp", ev);
	printf("selftest: %s\n", ev);

	/* Hold and take back: b sees the hold, then hears a again. */
	m = sipcore_mark();
	snprintf(line, sizeof(line), "hold %s", acall);
	command(line);
	if (await(m, "CALL_HOLD", "\"account\":\"b\"", ev, sizeof(ev)))
		return failed("hold", NULL);
	/* The hold's re-INVITE is answered before the next one goes out. */
	{
		int at = sipcore_wait(m, "CALL_REMOTE_SDP",
				      "\"param\":\"answer\"", WAIT_MS, ev,
				      sizeof(ev));
		while (at >= 0 && !strstr(ev, "\"account\":\"a\""))
			at = sipcore_wait((unsigned)at + 1, "CALL_REMOTE_SDP",
					  "\"param\":\"answer\"", WAIT_MS,
					  ev, sizeof(ev));
		if (at < 0)
			return failed("hold answered", NULL);
	}
	m = sipcore_mark();
	snprintf(line, sizeof(line), "resume %s", acall);
	command(line);
	if (await(m, "CALL_RESUME", "\"account\":\"b\"", ev, sizeof(ev)))
		return failed("resume", NULL);
	if (both_hear(ev, sizeof(ev)))
		return failed("audio after hold", ev);
	printf("selftest: hold and resume\n");

	/* DTMF from a reaches b, key by key (RFC 4733). */
	m = sipcore_mark();
	snprintf(line, sizeof(line), "dtmf %s 159#", acall);
	command(line);
	{
		static const char keys[] = "159#";
		unsigned from = m;
		for (i = 0; keys[i]; i++) {
			char param[32];
			int at;
			snprintf(param, sizeof(param), "\"param\":\"%c\"",
				 keys[i]);
			at = sipcore_wait(from, "CALL_DTMF_START", param,
					  WAIT_MS, ev, sizeof(ev));
			if (at < 0 || !strstr(ev, "\"account\":\"b\""))
				return failed("dtmf", param);
			from = (unsigned)at + 1;
		}
	}
	printf("selftest: dtmf 159#\n");

	/* a hangs up; both calls end. */
	m = sipcore_mark();
	snprintf(line, sizeof(line), "hangup %s", acall);
	command(line);
	if (await(m, "CALL_CLOSED", "\"account\":\"b\"", ev, sizeof(ev)))
		return failed("hangup", NULL);
	sipcore_stop();
	printf("selftest: ok\n");
	return 0;
}
