lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'fastlane/plugin/convert_xcodeproj/version'

Gem::Specification.new do |spec|
  spec.name          = 'fastlane-plugin-convert_xcodeproj'
  spec.version       = Fastlane::ConvertXcodeproj::VERSION
  spec.author        = 'caselett'
  spec.email         = 'romashenko.sergey@gmail.com'

  spec.summary       = 'Converts xcodeproj from xcproj to pbxproj and from pbxproj to xcproj formats'
  spec.homepage      = "https://github.com/caselett/fastlane-plugin-convert_xcodeproj"
  spec.license       = "MIT"

  spec.files         = Dir["lib/**/*"] + %w(README.md LICENSE)
  spec.require_paths = ['lib']
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.required_ruby_version = '>= 2.4'
end