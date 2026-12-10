/*
 * sipcore: the native SIP engine of the NeoPBX apps, a small C facade over
 * baresip and libre that Dart reaches through FFI.
 *
 * The engine runs its own thread. Commands are lines of text queued to that
 * thread; events come back as one JSON object per call of the event
 * callback, on the engine thread. Dart listens with
 * NativeCallable.listener, which may be called from any thread.
 */
#ifndef SIPCORE_H
#define SIPCORE_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32) && defined(SIPCORE_BUILD)
#define SIPCORE_API __declspec(dllexport)
#elif defined(_WIN32)
#define SIPCORE_API __declspec(dllimport)
#else
#define SIPCORE_API __attribute__((visibility("default")))
#endif

/* Called on the engine thread with one JSON object. The string is valid
 * only during the call. */
typedef void (*sipcore_event_cb)(const char *json, void *arg);

/* Starts the engine with a baresip configuration (the text of a config
 * file; NULL for the defaults) and waits until it is ready. Returns 0 or an
 * errno value. Only one engine runs per process. */
SIPCORE_API int sipcore_start(const char *config, sipcore_event_cb cb,
			      void *arg);

/* Queues one command for the engine thread. Returns 0 when it was queued;
 * its result comes back as an event. Safe from any thread. */
SIPCORE_API int sipcore_command(const char *line);

/* Stops the engine: hangs up, unregisters, ends the thread. */
SIPCORE_API void sipcore_stop(void);

/* Events by number, for callers that cannot take a string on another
 * thread (Dart's NativeCallable.listener runs later, on its isolate): the
 * notify callback gets each new event's index from the engine thread, and
 * sipcore_event copies event index into out. It returns the event's length
 * (more than outsz - 1 when it was cut), or -1 when there is no such
 * event. Set the callback after sipcore_start. */
typedef void (*sipcore_notify_cb)(int index);
SIPCORE_API void sipcore_set_notify(sipcore_notify_cb cb);
SIPCORE_API int sipcore_event(unsigned index, char *out, size_t outsz);

/* For tests: the number of events so far, and a wait for the first event
 * at or after index from that contains both a and b (either may be NULL).
 * Returns the event's index and copies it into out, or -1 after
 * timeout_ms. */
SIPCORE_API unsigned sipcore_mark(void);
SIPCORE_API int sipcore_wait(unsigned from, const char *a, const char *b,
			     int timeout_ms, char *out, size_t outsz);

/* The versions of the facade, baresip and libre. */
SIPCORE_API const char *sipcore_version(void);

#ifdef __cplusplus
}
#endif

#endif
