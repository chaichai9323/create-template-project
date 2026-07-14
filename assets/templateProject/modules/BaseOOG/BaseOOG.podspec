
Pod::Spec.new do |s|
  s.name             = 'BaseOOG'
  s.version          = '0.1.0'
  s.summary          = 'A short description of Rotation.'

# This description is used to generate tags and improve search results.
#   * Think: What does it do? Why did you write it? What is the focus?
#   * Try to keep it short, snappy and to the point.
#   * Write the description between the DESC delimiters below.
#   * Finally, don't worry about the indent, CocoaPods strips it!

  s.description      = <<-DESC
TODO: Add long description of the pod here.
                       DESC

  s.homepage         = "https://github.com/chaichai9323/#{s.name}"
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'chaichai9323' => 'chailintao@laien.io' }
  s.source           = { :git => "https://github.com/chaichai9323/#{s.name}.git", :tag => s.version.to_s }
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'
  s.static_framework = true
  
  s.ios.deployment_target = '15.0'

  s.source_files = "Sources/**/*"
  
  # fireBase
  s.dependency 'Firebase', '~> 11.15.0'
  s.dependency 'Firebase/Crashlytics'
  s.dependency 'Firebase/Analytics'
  s.dependency 'Firebase/Performance'
  s.dependency 'Firebase/Core'
  s.dependency 'Firebase/Messaging'
  s.dependency 'Firebase/InAppMessaging'
  s.dependency 'Firebase/RemoteConfig'
  #IAPManager
  s.dependency 'IAPManager/RC', '~> 11.6.5'
  s.dependency 'IAPManager/Superwall', '~> 11.6.5'
  # FIREvent
  s.dependency 'FIREvents/Core', '~> 6.3.0'
  s.dependency 'FIREvents/FirebaseAdapter', '~> 6.3.0'
  s.dependency 'FIREvents/MixPanelSwiftAdapter', '~> 6.3.0'
  s.dependency 'FIREvents/AppsFlyerAdapter', '~> 6.3.0'
  s.dependency 'Components','~> 0.1.10.1'
  s.dependency 'Onboarding', '~> 23.0.5'
  # other
  s.dependency 'Ruler', '~> 20.0.5'
  s.dependency 'OOGReview','~> 22.0.7'
  s.dependency 'OOGMoya/Core'
  s.dependency 'OOGMoya/Plugins'
  
  s.dependency 'SDWebImage'
  s.dependency 'lottie-ios'
end
