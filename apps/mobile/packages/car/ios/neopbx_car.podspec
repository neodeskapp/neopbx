Pod::Spec.new do |s|
  s.name             = 'neopbx_car'
  s.version          = '0.0.1'
  s.summary          = 'CarPlay and Siri calling bridge for NeoPBX.'
  s.description      = <<-DESC
CarPlay communication templates, Siri call intents and contact donation for NeoPBX.
                       DESC
  s.homepage         = 'https://neopbx.org'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'NeoPBX' => 'support@neode.sk' }
  s.source           = { :path => '.' }
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.default_subspec  = 'Core'

  s.subspec 'Core' do |core|
    core.source_files = 'neopbx_car/Sources/neopbx_car/**/*'
  end

  s.subspec 'CarPlay' do |cp|
    cp.dependency 'neopbx_car/Core'
    cp.source_files = 'neopbx_car/Sources/neopbx_car_carplay/**/*'
    cp.frameworks = 'CarPlay', 'Intents'
    cp.pod_target_xcconfig = { 'SWIFT_ACTIVE_COMPILATION_CONDITIONS' => '$(inherited) NEOPBX_CARPLAY_POD' }
  end

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.9'
  s.resource_bundles = { 'neopbx_car_privacy' => ['neopbx_car/Sources/neopbx_car/PrivacyInfo.xcprivacy'] }
end
