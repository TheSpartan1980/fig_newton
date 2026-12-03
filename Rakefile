#!/usr/bin/env rake
# frozen_string_literal: true

# Deliberately not requiring 'bundler/gem_tasks': its `release` task pushes the
# gem to RubyGems, and this fork is released with GitHub tags only. Build with
# `gem build fig_newton.gemspec` when a gemspec smoke test is wanted; see
# RELEASING.md.

require 'rspec/core/rake_task'
require 'cucumber'
require 'cucumber/rake/task'

RSpec::Core::RakeTask.new(:spec) do |spec|
  spec.ruby_opts = '-I lib:spec'
  spec.pattern = 'spec/**/*_spec.rb'
end
task :spec

Cucumber::Rake::Task.new(:features, 'Run features') do |t|
  t.profile = 'default'
end

desc 'Run all specs and cukes'
task test: %w[spec features]

task :lib do
  $LOAD_PATH.unshift(File.expand_path('lib', File.dirname(__FILE__)))
end

task default: :test
