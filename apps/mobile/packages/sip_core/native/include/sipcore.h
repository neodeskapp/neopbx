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

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32)
#define SIPCORE_API __declspec(dllexport)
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

/* The versions of the facade, baresip and libre. */
SIPCORE_API const char *sipcore_version(void);

#ifdef __cplusplus
}
#endif

#endif
