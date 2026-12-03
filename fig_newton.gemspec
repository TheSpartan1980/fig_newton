# frozen_string_literal: true

require File.expand_path('lib/fig_newton/version', __dir__)

Gem::Specification.new do |gem|
  gem.authors       = ['Jeff Morgan', 'Steve Jackson']
  gem.email         = ['jeff.morgan@leandog.com', 'steve.jackson@leandogsoftware.com']
  gem.license       = 'MIT'
  gem.description   = 'Provides a simple mechanism to maintain and use different configurations stored in yml files.'
  gem.summary       = 'YAML configuration files for test suites'
  gem.homepage      = 'https://github.com/TheSpartan1980/fig_newton'

  gem.executables   = `git ls-files -- bin/*`.split("\n").map { |f| File.basename(f) }
  gem.files         = `git ls-files`.split("\n")
  gem.name          = 'fig_newton'
  gem.require_paths         = ['lib']
  gem.required_ruby_version = '>= 3.3'
  gem.version               = FigNewton::VERSION

  gem.add_dependency 'yml_reader', '~> 0.7'

  gem.add_development_dependency 'cucumber', '~> 12.0'
  gem.add_development_dependency 'rspec', '~> 3.13'
  # Pinned: Gemfile.lock is not committed, and NewCops: enable means a new
  # RuboCop release can fail CI without a code change.
  gem.add_development_dependency 'rubocop', '~> 1.93'
  gem.add_development_dependency 'rubocop-rspec', '~> 3.11'
  gem.metadata['rubygems_mfa_required'] = 'true'
end
