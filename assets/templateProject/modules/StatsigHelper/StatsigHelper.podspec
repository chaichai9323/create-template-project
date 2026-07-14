
Pod::Spec.new do |s|
  s.name             = 'StatsigHelper'
  s.version          = '0.1.0'
  s.summary          = 'A short description of StatsigHelper.'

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
  
  s.ios.deployment_target = '14.0'

  s.source_files = "Sources/**/*"
  
  # s.public_header_files = 'Pod/Classes/**/*.`h`'
  # s.frameworks = 'UIKit', 'MapKit'
  s.dependency 'Statsig', '~> 1.39'
  s.dependency "Components", "~> 0.1.0"
end
