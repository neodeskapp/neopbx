Pod::Spec.new do |s|
  s.name             = 'telecom'
  s.version          = '0.0.1'
  s.summary          = 'Native call system integration for NeoPBX.'
  s.description      = <<-DESC
CallKit, PushKit, AVAudioSession and proximity sensor integration for NeoPBX.
                       DESC
  s.homepage         = 'https://neopbx.org'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'NeoPBX' => 'support@neode.sk' }
  s.source           = { :path => '.' }
  s.source_files = 'telecom/Sources/telecom/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '16.0'
  s.frameworks = 'CallKit', 'PushKit', 'AVFAudio', 'UserNotifications', 'UIKit'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.9'
  s.resource_bundles = {'telecom_privacy' => ['telecom/Sources/telecom/PrivacyInfo.xcprivacy']}
end
