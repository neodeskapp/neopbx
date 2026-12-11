#include "desktop_sound.h"

// clang-format off
#include <windows.h>
#include <mmsystem.h>
// clang-format on

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>
#include <variant>

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;

std::unique_ptr<flutter::MethodChannel<EncodableValue>> g_channel;
// PlaySound reads the file name while it plays: keep it.
std::wstring g_path;

std::wstring Wide(const std::string& utf8) {
  if (utf8.empty()) return std::wstring();
  int size = MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
  std::wstring out(size, L'\0');
  MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), out.data(), size);
  return out;
}

}  // namespace

void RegisterDesktopSoundChannel(flutter::BinaryMessenger* messenger) {
  g_channel = std::make_unique<flutter::MethodChannel<EncodableValue>>(
      messenger, "org.neopbx.app/desktop_sound", &flutter::StandardMethodCodec::GetInstance());
  g_channel->SetMethodCallHandler([](const flutter::MethodCall<EncodableValue>& call,
                                     std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {
    const auto* args = std::get_if<EncodableMap>(call.arguments());
    if (call.method_name() == "play" && args != nullptr) {
      auto path = args->find(EncodableValue("path"));
      auto loop = args->find(EncodableValue("loop"));
      if (path == args->end() || !std::holds_alternative<std::string>(path->second)) {
        result->Error("bad_args", "path");
        return;
      }
      bool looped = loop != args->end() && std::holds_alternative<bool>(loop->second) &&
                    std::get<bool>(loop->second);
      PlaySoundW(nullptr, nullptr, 0);
      g_path = Wide(std::get<std::string>(path->second));
      DWORD flags = SND_FILENAME | SND_ASYNC | SND_NODEFAULT | (looped ? SND_LOOP : 0);
      if (!PlaySoundW(g_path.c_str(), nullptr, flags)) {
        result->Error("play_failed", "PlaySound refused the file");
        return;
      }
      result->Success();
    } else if (call.method_name() == "stop") {
      PlaySoundW(nullptr, nullptr, 0);
      result->Success();
    } else {
      result->NotImplemented();
    }
  });
}
