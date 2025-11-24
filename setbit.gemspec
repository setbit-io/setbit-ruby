# frozen_string_literal: true

require_relative "lib/setbit/version"

Gem::Specification.new do |spec|
  spec.name = "setbit"
  spec.version = SetBit::VERSION
  spec.authors = ["SetBit"]
  spec.email = ["support@setbit.io"]

  spec.summary = "Ruby SDK for SetBit feature flags and A/B testing"
  spec.description = "Simple and powerful feature flag and A/B testing client for SetBit. " \
                     "Provides boolean flags, weighted variant distribution, and conversion tracking."
  spec.homepage = "https://setbit.io"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/setbit/setbit-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/setbit/setbit-ruby/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/setbit/setbit-ruby/issues"
  spec.metadata["documentation_uri"] = "https://docs.setbit.io"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir[
    "lib/**/*.rb",
    "README.md",
    "CHANGELOG.md",
    "LICENSE",
    "setbit.gemspec"
  ]

  spec.require_paths = ["lib"]

  # Runtime dependencies
  # Using only standard library for HTTP - no external dependencies!

  # Development dependencies
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "webmock", "~> 3.18"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rubocop", "~> 1.50"
  spec.add_development_dependency "yard", "~> 0.9"
end
