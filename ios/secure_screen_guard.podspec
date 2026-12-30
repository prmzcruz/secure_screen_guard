Pod::Spec.new do |s|
  s.name             = 'secure_screen_guard'
  s.version          = '1.0.0'
  s.summary          = 'Prevent screenshots and screen recording and shield app previews on iOS.'
  s.description      = <<-DESC
Protects sensitive Flutter screens on iOS using a secure layer, an app-switcher blur overlay, and screenshot/recording event notifications.
                       DESC
  s.homepage         = 'https://github.com/prmzcruz/secure_screen_guard'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Name' => 'premkumar848934@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
