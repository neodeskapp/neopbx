/*
 * Test audio drivers, see testaudio.h.
 *
 * "sctest,<hz>" plays a sine of that frequency, any other device the one
 * set by testaudio_set_tone(), at about -12 dBFS (0 Hz is silence). "sctest,probe" pulls what the call
 * plays and cuts it into 20 ms blocks; for each block it keeps the level
 * and the share of the block's energy at each of the phone farm's eight
 * table tones. "hears" reports the last 200 ms of every open player.
 */
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include <re.h>
#include <re_atomic.h>
#include <rem.h>
#include <baresip.h>
#include "testaudio.h"

#define PI 3.14159265358979323846
#define NTONES 8
#define NBLOCKS 10              /* 200 ms */
#define AMPLITUDE (0.25 * 32767.0)

static const int tones[NTONES] = {1550, 1700, 1900, 2000, 2200, 2500, 2700,
				  2800};

static RE_ATOMIC int tone_hz;
static struct ausrc *src;
static struct auplay *play;
static mtx_t probes_lock;
static struct list probes;
static unsigned next_id;

struct ausrc_st {
	struct ausrc_prm prm;
	int hz;                 /* the device's own tone, 0: the global one */
	size_t sampc;
	RE_ATOMIC bool run;
	thrd_t thread;
	ausrc_read_h *rh;
	void *arg;
	double phase;
};

struct block {
	uint64_t at;            /* ms */
	double dbfs;
	double frac[NTONES];
};

struct auplay_st {
	struct le le;
	struct auplay_prm prm;
	size_t sampc;
	RE_ATOMIC bool run;
	thrd_t thread;
	auplay_write_h *wh;
	void *arg;
	unsigned id;
	char *dev;
	/* the block being filled */
	int16_t *buf;
	size_t bufn;
	size_t blockn;
	/* the newest blocks, a ring */
	struct block blocks[NBLOCKS];
	size_t nblocks;
	size_t head;
};


void testaudio_set_tone(int hz)
{
	re_atomic_rlx_set(&tone_hz, hz);
}


static void src_destructor(void *arg)
{
	struct ausrc_st *st = arg;

	if (re_atomic_rlx(&st->run)) {
		re_atomic_rlx_set(&st->run, false);
		thrd_join(st->thread, NULL);
	}
}


static int src_thread(void *arg)
{
	struct ausrc_st *st = arg;
	uint64_t ts = tmr_jiffies();
	int16_t *sampv;

	sampv = mem_zalloc(st->sampc * sizeof(int16_t), NULL);
	if (!sampv)
		return ENOMEM;
	while (re_atomic_rlx(&st->run)) {
		struct auframe af;
		int hz = st->hz ? st->hz : re_atomic_rlx(&tone_hz);
		size_t frames = st->sampc / st->prm.ch;
		size_t i, c;

		if (ts > tmr_jiffies()) {
			sys_msleep(2);
			continue;
		}
		for (i = 0; i < frames; i++) {
			int16_t s = 0;
			if (hz > 0) {
				s = (int16_t)(AMPLITUDE * sin(st->phase));
				st->phase += 2 * PI * hz / st->prm.srate;
				if (st->phase > 2 * PI)
					st->phase -= 2 * PI;
			}
			for (c = 0; c < st->prm.ch; c++)
				sampv[i * st->prm.ch + c] = s;
		}
		auframe_init(&af, AUFMT_S16LE, sampv, st->sampc,
			     st->prm.srate, st->prm.ch);
		af.timestamp = ts * 1000;
		st->rh(&af, st->arg);
		ts += st->prm.ptime;
	}
	mem_deref(sampv);
	return 0;
}


static int src_alloc(struct ausrc_st **stp, const struct ausrc *as,
		     struct ausrc_prm *prm, const char *device,
		     ausrc_read_h *rh, ausrc_error_h *errh, void *arg)
{
	struct ausrc_st *st;
	(void)as;
	(void)errh;

	if (!stp || !prm || !rh)
		return EINVAL;
	if (prm->fmt != AUFMT_S16LE)
		return ENOTSUP;
	st = mem_zalloc(sizeof(*st), src_destructor);
	if (!st)
		return ENOMEM;
	st->prm = *prm;
	st->rh = rh;
	st->arg = arg;
	st->hz = device ? atoi(device) : 0;
	st->sampc = prm->srate * prm->ch * prm->ptime / 1000;
	re_atomic_rlx_set(&st->run, true);
	if (thrd_create(&st->thread, src_thread, st) != thrd_success) {
		re_atomic_rlx_set(&st->run, false);
		mem_deref(st);
		return EAGAIN;
	}
	*stp = st;
	return 0;
}


/* The share of a block's energy at hz: 1 for a pure tone at hz. */
static double goertzel_share(const int16_t *x, size_t n, uint32_t srate,
			     int hz, double energy)
{
	double w = 2 * PI * hz / srate;
	double coeff = 2 * cos(w);
	double s0, s1 = 0, s2 = 0, power;
	size_t i;

	if (energy <= 0)
		return 0;
	for (i = 0; i < n; i++) {
		s0 = x[i] + coeff * s1 - s2;
		s2 = s1;
		s1 = s0;
	}
	power = s1 * s1 + s2 * s2 - coeff * s1 * s2;
	return 2 * power / ((double)n * energy);
}


static void analyse_block(struct auplay_st *st)
{
	struct block b;
	double energy = 0, rms;
	size_t i;

	for (i = 0; i < st->blockn; i++)
		energy += (double)st->buf[i] * st->buf[i];
	rms = sqrt(energy / st->blockn);
	b.at = tmr_jiffies();
	b.dbfs = rms > 0 ? 20 * log10(rms / 32768.0) : -120;
	for (i = 0; i < NTONES; i++)
		b.frac[i] = goertzel_share(st->buf, st->blockn, st->prm.srate,
					   tones[i], energy);
	mtx_lock(&probes_lock);
	st->blocks[st->head] = b;
	st->head = (st->head + 1) % NBLOCKS;
	if (st->nblocks < NBLOCKS)
		st->nblocks++;
	mtx_unlock(&probes_lock);
}


static void play_destructor(void *arg)
{
	struct auplay_st *st = arg;

	if (re_atomic_rlx(&st->run)) {
		re_atomic_rlx_set(&st->run, false);
		thrd_join(st->thread, NULL);
	}
	mtx_lock(&probes_lock);
	list_unlink(&st->le);
	mtx_unlock(&probes_lock);
	mem_deref(st->buf);
	mem_deref(st->dev);
}


static int play_thread(void *arg)
{
	struct auplay_st *st = arg;
	uint64_t ts = tmr_jiffies();
	int16_t *sampv;

	sampv = mem_zalloc(st->sampc * sizeof(int16_t), NULL);
	if (!sampv)
		return ENOMEM;
	while (re_atomic_rlx(&st->run)) {
		struct auframe af;
		size_t frames = st->sampc / st->prm.ch;
		size_t i;

		if (ts > tmr_jiffies()) {
			sys_msleep(2);
			continue;
		}
		auframe_init(&af, AUFMT_S16LE, sampv, st->sampc,
			     st->prm.srate, st->prm.ch);
		af.timestamp = ts * 1000;
		st->wh(&af, st->arg);
		/* The first channel, in 20 ms blocks. */
		for (i = 0; i < frames; i++) {
			st->buf[st->bufn++] = sampv[i * st->prm.ch];
			if (st->bufn == st->blockn) {
				analyse_block(st);
				st->bufn = 0;
			}
		}
		ts += st->prm.ptime;
	}
	mem_deref(sampv);
	return 0;
}


static int play_alloc(struct auplay_st **stp, const struct auplay *ap,
		      struct auplay_prm *prm, const char *device,
		      auplay_write_h *wh, void *arg)
{
	struct auplay_st *st;
	(void)ap;

	if (!stp || !prm || !wh)
		return EINVAL;
	if (prm->fmt != AUFMT_S16LE)
		return ENOTSUP;
	st = mem_zalloc(sizeof(*st), play_destructor);
	if (!st)
		return ENOMEM;
	st->prm = *prm;
	st->wh = wh;
	st->arg = arg;
	st->sampc = prm->srate * prm->ch * prm->ptime / 1000;
	st->blockn = prm->srate / 50;
	st->buf = mem_zalloc(st->blockn * sizeof(int16_t), NULL);
	if (!st->buf || str_dup(&st->dev, device ? device : "")) {
		mem_deref(st);
		return ENOMEM;
	}
	mtx_lock(&probes_lock);
	st->id = ++next_id;
	list_append(&probes, &st->le, st);
	mtx_unlock(&probes_lock);
	re_atomic_rlx_set(&st->run, true);
	if (thrd_create(&st->thread, play_thread, st) != thrd_success) {
		re_atomic_rlx_set(&st->run, false);
		mem_deref(st);
		return EAGAIN;
	}
	*stp = st;
	return 0;
}


/* {"type":"hears","players":[{"id":1,"blocks":10,"age_ms":12,
 *  "max_dbfs":-12.1,"min_dbfs":-12.3,"tones":{"1550":0.99,...}}]}
 * "tones" holds each tone's smallest share over the blocks, "max" its
 * largest. Only blocks of the last 200 ms count. */
int testaudio_hears_json(struct re_printf *pf, void *arg)
{
	uint64_t now = tmr_jiffies();
	struct le *le;
	int err = 0;
	bool first = true;
	(void)arg;

	err |= re_hprintf(pf, "{\"type\":\"hears\",\"players\":[");
	mtx_lock(&probes_lock);
	for (le = probes.head; le; le = le->next) {
		struct auplay_st *st = le->data;
		double minf[NTONES], maxf[NTONES];
		double maxdb = -200, mindb = 200;
		uint64_t newest = 0;
		size_t i, k, n = 0;

		for (k = 0; k < NTONES; k++) {
			minf[k] = 1e9;
			maxf[k] = 0;
		}
		for (i = 0; i < st->nblocks; i++) {
			const struct block *b = &st->blocks[i];
			if (now - b->at > 200)
				continue;
			n++;
			if (b->at > newest)
				newest = b->at;
			if (b->dbfs > maxdb)
				maxdb = b->dbfs;
			if (b->dbfs < mindb)
				mindb = b->dbfs;
			for (k = 0; k < NTONES; k++) {
				if (b->frac[k] < minf[k])
					minf[k] = b->frac[k];
				if (b->frac[k] > maxf[k])
					maxf[k] = b->frac[k];
			}
		}
		err |= re_hprintf(pf, "%s{\"id\":%u,\"device\":\"%s\","
				  "\"blocks\":%zu,"
				  "\"age_ms\":%llu,\"max_dbfs\":%.1f,"
				  "\"min_dbfs\":%.1f,\"tones\":{",
				  first ? "" : ",", st->id, st->dev, n,
				  n ? (unsigned long long)(now - newest) : 0ULL,
				  n ? maxdb : -120.0, n ? mindb : -120.0);
		for (k = 0; k < NTONES; k++)
			err |= re_hprintf(pf, "%s\"%d\":%.3f", k ? "," : "",
					  tones[k], n ? minf[k] : 0.0);
		err |= re_hprintf(pf, "},\"max\":{");
		for (k = 0; k < NTONES; k++)
			err |= re_hprintf(pf, "%s\"%d\":%.3f", k ? "," : "",
					  tones[k], maxf[k]);
		err |= re_hprintf(pf, "}}");
		first = false;
	}
	mtx_unlock(&probes_lock);
	err |= re_hprintf(pf, "]}");
	return err;
}


int testaudio_register(void)
{
	int err;

	mtx_init(&probes_lock, mtx_plain);
	list_init(&probes);
	err  = ausrc_register(&src, baresip_ausrcl(), "sctest", src_alloc);
	err |= auplay_register(&play, baresip_auplayl(), "sctest", play_alloc);
	return err;
}


void testaudio_unregister(void)
{
	src = mem_deref(src);
	play = mem_deref(play);
	mtx_destroy(&probes_lock);
}
