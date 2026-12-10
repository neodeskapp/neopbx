#include "install_key.h"

// clang-format off
#include <windows.h>
#include <bcrypt.h>
#include <ncrypt.h>
#include <shlobj.h>
// clang-format on

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <iterator>
#include <memory>
#include <string>
#include <utility>
#include <variant>
#include <vector>

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;
using Result = std::unique_ptr<flutter::MethodResult<EncodableValue>>;
using Bytes = std::vector<uint8_t>;

struct ProviderHandle {
  NCRYPT_PROV_HANDLE h = 0;
  ~ProviderHandle() {
    if (h) NCryptFreeObject(h);
  }
};

struct KeyHandle {
  NCRYPT_KEY_HANDLE h = 0;
  ~KeyHandle() {
    if (h) NCryptFreeObject(h);
  }
  void Reset() {
    if (h) NCryptFreeObject(h);
    h = 0;
  }
};

// The TPM first; the software provider where there is none or it refuses.
const std::pair<LPCWSTR, bool> kProviders[] = {
    {MS_PLATFORM_CRYPTO_PROVIDER, true},
    {MS_KEY_STORAGE_PROVIDER, false},
};

std::string Utf8(const std::wstring& wide) {
  if (wide.empty()) return std::string();
  int size = WideCharToMultiByte(CP_UTF8, 0, wide.data(),
                                 static_cast<int>(wide.size()), nullptr, 0,
                                 nullptr, nullptr);
  std::string out(size, '\0');
  WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()),
                      out.data(), size, nullptr, nullptr);
  return out;
}

// Dart checks the id against [A-Za-z0-9._-]{1,128}; checked again here.
bool ValidKeyId(const std::string& id) {
  if (id.empty() || id.size() > 128) return false;
  for (char c : id) {
    bool ok = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
              (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-';
    if (!ok) return false;
  }
  return true;
}

std::wstring KeyName(const std::string& id) {
  return L"NeoPBX-install-" + std::wstring(id.begin(), id.end());
}

bool OpenKey(const std::wstring& name, KeyHandle& key, bool& hardware) {
  for (const auto& [provider, hw] : kProviders) {
    ProviderHandle p;
    if (NCryptOpenStorageProvider(&p.h, provider, 0) != ERROR_SUCCESS) continue;
    if (NCryptOpenKey(p.h, &key.h, name.c_str(), 0, 0) == ERROR_SUCCESS) {
      hardware = hw;
      return true;
    }
    key.h = 0;
  }
  return false;
}

bool CreateKey(const std::wstring& name, KeyHandle& key, bool& hardware) {
  for (const auto& [provider, hw] : kProviders) {
    ProviderHandle p;
    if (NCryptOpenStorageProvider(&p.h, provider, 0) != ERROR_SUCCESS) continue;
    if (NCryptCreatePersistedKey(p.h, &key.h, BCRYPT_ECDSA_P256_ALGORITHM,
                                 name.c_str(), 0,
                                 NCRYPT_OVERWRITE_KEY_FLAG) != ERROR_SUCCESS) {
      key.h = 0;
      continue;
    }
    // Never exportable, also not once (the software provider's default
    // already; said here so no default can change it).
    DWORD policy = 0;
    NCryptSetProperty(key.h, NCRYPT_EXPORT_POLICY_PROPERTY,
                      reinterpret_cast<PBYTE>(&policy), sizeof(policy),
                      NCRYPT_PERSIST_FLAG);
    if (NCryptFinalizeKey(key.h, 0) == ERROR_SUCCESS) {
      hardware = hw;
      return true;
    }
    NCryptDeleteKey(key.h, 0);  // frees the handle
    key.h = 0;
  }
  return false;
}

bool PublicXY(const KeyHandle& key, Bytes& x, Bytes& y) {
  DWORD size = 0;
  if (NCryptExportKey(key.h, 0, BCRYPT_ECCPUBLIC_BLOB, nullptr, nullptr, 0,
                      &size, 0) != ERROR_SUCCESS) {
    return false;
  }
  Bytes blob(size);
  if (NCryptExportKey(key.h, 0, BCRYPT_ECCPUBLIC_BLOB, nullptr, blob.data(),
                      size, &size, 0) != ERROR_SUCCESS) {
    return false;
  }
  if (size < sizeof(BCRYPT_ECCKEY_BLOB)) return false;
  auto* header = reinterpret_cast<BCRYPT_ECCKEY_BLOB*>(blob.data());
  if (header->dwMagic != BCRYPT_ECDSA_PUBLIC_P256_MAGIC ||
      header->cbKey != 32 || size < sizeof(BCRYPT_ECCKEY_BLOB) + 64) {
    return false;
  }
  const uint8_t* p = blob.data() + sizeof(BCRYPT_ECCKEY_BLOB);
  x.assign(p, p + 32);
  y.assign(p + 32, p + 64);
  return true;
}

// One INTEGER of a DER ECDSA signature from 32 unsigned big-endian bytes.
void DerInteger(const uint8_t* value, Bytes& out) {
  size_t start = 0;
  while (start < 31 && value[start] == 0) start++;
  bool pad = (value[start] & 0x80) != 0;
  out.push_back(0x02);
  out.push_back(static_cast<uint8_t>(32 - start + (pad ? 1 : 0)));
  if (pad) out.push_back(0x00);
  out.insert(out.end(), value + start, value + 32);
}

// The platform channel answers DER, as Android's and iOS's do.
Bytes RawToDer(const Bytes& raw) {
  Bytes r, s;
  DerInteger(raw.data(), r);
  DerInteger(raw.data() + 32, s);
  Bytes out = {0x30, static_cast<uint8_t>(r.size() + s.size())};
  out.insert(out.end(), r.begin(), r.end());
  out.insert(out.end(), s.begin(), s.end());
  return out;
}

const std::string* StringArg(const EncodableMap* args, const char* name) {
  if (!args) return nullptr;
  auto it = args->find(EncodableValue(name));
  if (it == args->end()) return nullptr;
  return std::get_if<std::string>(&it->second);
}

const Bytes* BytesArg(const EncodableMap* args, const char* name) {
  if (!args) return nullptr;
  auto it = args->find(EncodableValue(name));
  if (it == args->end()) return nullptr;
  return std::get_if<Bytes>(&it->second);
}

void EnsureKey(const std::string& id, Result result) {
  std::wstring name = KeyName(id);
  KeyHandle key;
  bool hardware = false;
  if (!OpenKey(name, key, hardware) && !CreateKey(name, key, hardware)) {
    result->Error("key_error", "Windows could not make the install key");
    return;
  }
  Bytes x, y;
  if (!PublicXY(key, x, y)) {
    result->Error("key_error", "Windows gave no public key");
    return;
  }
  result->Success(EncodableValue(EncodableMap{
      {EncodableValue("x"), EncodableValue(x)},
      {EncodableValue("y"), EncodableValue(y)},
      {EncodableValue("hardwareBacked"), EncodableValue(hardware)},
  }));
}

void Sign(const std::string& id, const Bytes& message, Result result) {
  KeyHandle key;
  bool hardware = false;
  if (!OpenKey(KeyName(id), key, hardware)) {
    result->Error("key_not_found", "install key missing");
    return;
  }
  uint8_t hash[32];
  if (!BCRYPT_SUCCESS(BCryptHash(BCRYPT_SHA256_ALG_HANDLE, nullptr, 0,
                                 const_cast<PUCHAR>(message.data()),
                                 static_cast<ULONG>(message.size()), hash,
                                 sizeof(hash)))) {
    result->Error("sign_failed", "hash failed");
    return;
  }
  DWORD size = 0;
  if (NCryptSignHash(key.h, nullptr, hash, sizeof(hash), nullptr, 0, &size,
                     0) != ERROR_SUCCESS ||
      size != 64) {
    result->Error("sign_failed", "signature size");
    return;
  }
  Bytes raw(size);
  if (NCryptSignHash(key.h, nullptr, hash, sizeof(hash), raw.data(), size,
                     &size, 0) != ERROR_SUCCESS) {
    result->Error("sign_failed", "Windows could not sign");
    return;
  }
  result->Success(EncodableValue(RawToDer(raw)));
}

void DeleteKey(const std::string& id, Result result) {
  std::wstring name = KeyName(id);
  // A key can be in both providers after a TPM came or went: delete each.
  for (const auto& [provider, hw] : kProviders) {
    ProviderHandle p;
    if (NCryptOpenStorageProvider(&p.h, provider, 0) != ERROR_SUCCESS) continue;
    KeyHandle key;
    if (NCryptOpenKey(p.h, &key.h, name.c_str(), 0, 0) == ERROR_SUCCESS) {
      NCryptDeleteKey(key.h, 0);  // frees the handle
      key.h = 0;
    } else {
      key.h = 0;
    }
  }
  result->Success();
}

std::string InstallName() {
  wchar_t buffer[MAX_COMPUTERNAME_LENGTH + 64] = {0};
  DWORD size = static_cast<DWORD>(std::size(buffer));
  if (!GetComputerNameExW(ComputerNamePhysicalDnsHostname, buffer, &size) ||
      size == 0) {
    return "NeoPBX";
  }
  return "NeoPBX on " + Utf8(std::wstring(buffer, size));
}

std::string LockDirectory() {
  PWSTR base = nullptr;
  if (SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr, &base) != S_OK) {
    if (base) CoTaskMemFree(base);
    return std::string();
  }
  std::wstring dir = std::wstring(base) + L"\\NeoPBX\\locks";
  CoTaskMemFree(base);
  int rc = SHCreateDirectoryExW(nullptr, dir.c_str(), nullptr);
  if (rc != ERROR_SUCCESS && rc != ERROR_ALREADY_EXISTS &&
      rc != ERROR_FILE_EXISTS) {
    return std::string();
  }
  return Utf8(dir);
}

void Handle(const flutter::MethodCall<EncodableValue>& call, Result result) {
  const auto* args = std::get_if<EncodableMap>(call.arguments());
  const std::string& method = call.method_name();
  if (method == "installName") {
    result->Success(EncodableValue(InstallName()));
    return;
  }
  if (method == "lockDirectory") {
    std::string dir = LockDirectory();
    if (dir.empty()) {
      result->Success();
    } else {
      result->Success(EncodableValue(dir));
    }
    return;
  }
  const std::string* id = StringArg(args, "keyId");
  if (method != "ensureKey" && method != "sign" && method != "deleteKey" &&
      method != "hasKey") {
    result->NotImplemented();
    return;
  }
  if (!id || !ValidKeyId(*id)) {
    result->Error("bad_args", "keyId");
    return;
  }
  if (method == "ensureKey") {
    EnsureKey(*id, std::move(result));
  } else if (method == "sign") {
    const Bytes* message = BytesArg(args, "message");
    if (!message) {
      result->Error("bad_args", "message");
      return;
    }
    Sign(*id, *message, std::move(result));
  } else if (method == "deleteKey") {
    DeleteKey(*id, std::move(result));
  } else {
    KeyHandle key;
    bool hardware = false;
    result->Success(EncodableValue(OpenKey(KeyName(*id), key, hardware)));
  }
}

}  // namespace

void RegisterInstallKeyChannel(flutter::BinaryMessenger* messenger) {
  // Lives as long as the process: the engine keeps the handler.
  static std::unique_ptr<flutter::MethodChannel<EncodableValue>> channel;
  channel = std::make_unique<flutter::MethodChannel<EncodableValue>>(
      messenger, "org.neopbx.app/install_key",
      &flutter::StandardMethodCodec::GetInstance());
  channel->SetMethodCallHandler(Handle);
}
