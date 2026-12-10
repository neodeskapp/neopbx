/*
 * sipcore-cli: the engine without a screen. Reads commands from standard
 * input, one per line (see src/sipcore.c), and writes every event as one
 * line of JSON to standard output. "quit" or the end of input stops it.
 *
 *   sipcore-cli [config-file]
 *   sipcore-cli --selftest <udp|tcp|tls> <codec> [srtp]   (selftest.c)
 *
 * The tests drive it this way; it is also how to try an account by hand.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sipcore.h"

int selftest(int argc, char *argv[]);

static void on_event(const char *json, void *arg)
{
	(void)arg;
	fputs(json, stdout);
	fputc('\n', stdout);
	fflush(stdout);
}

static char *read_file(const char *path)
{
	FILE *f = fopen(path, "rb");
	char *buf;
	long n;

	if (!f)
		return NULL;
	fseek(f, 0, SEEK_END);
	n = ftell(f);
	fseek(f, 0, SEEK_SET);
	buf = malloc((size_t)n + 1);
	if (buf && fread(buf, 1, (size_t)n, f) != (size_t)n) {
		free(buf);
		buf = NULL;
	}
	if (buf)
		buf[n] = '\0';
	fclose(f);
	return buf;
}

int main(int argc, char *argv[])
{
	char line[4096];
	char *config = NULL;
	int err;

	if (argc > 1 && 0 == strcmp(argv[1], "--selftest"))
		return selftest(argc - 2, argv + 2);
	if (argc > 1) {
		config = read_file(argv[1]);
		if (!config) {
			fprintf(stderr, "sipcore-cli: cannot read %s\n", argv[1]);
			return 2;
		}
	}
	err = sipcore_start(config, on_event, NULL);
	free(config);
	if (err) {
		fprintf(stderr, "sipcore-cli: start failed: %d\n", err);
		return 1;
	}
	printf("{\"type\":\"started\",\"version\":\"%s\"}\n", sipcore_version());
	fflush(stdout);
	while (fgets(line, sizeof(line), stdin)) {
		if (0 == strncmp(line, "quit", 4))
			break;
		if (line[0] == '\n' || line[0] == '#')
			continue;
		err = sipcore_command(line);
		if (err)
			fprintf(stderr, "sipcore-cli: command not queued: %d\n",
				err);
	}
	sipcore_stop();
	printf("{\"type\":\"stopped\"}\n");
	return 0;
}
