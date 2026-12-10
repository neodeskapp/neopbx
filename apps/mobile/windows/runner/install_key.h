#ifndef RUNNER_INSTALL_KEY_H_
#define RUNNER_INSTALL_KEY_H_

#include <flutter/binary_messenger.h>

// The channel org.neopbx.app/install_key (lib/core/platform/install_key.dart):
// one P-256 key per install and phone system that never leaves Windows' key
// storage. In the TPM (Microsoft Platform Crypto Provider) where the computer
// has one, else in the Microsoft Software Key Storage Provider, not
// exportable, for this Windows account only.
void RegisterInstallKeyChannel(flutter::BinaryMessenger* messenger);

#endif  // RUNNER_INSTALL_KEY_H_
