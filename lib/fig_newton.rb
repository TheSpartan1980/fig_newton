# frozen_string_literal: true

require 'fig_newton/version'
require 'fig_newton/node'
require 'fig_newton/missing'
require 'yml_reader'

# Loads configuration YAML files and exposes their keys as methods.
module FigNewton
  # Raised when a configuration file contains no YAML document at all, so a
  # typo'd or half-written file fails with its own name rather than a TypeError
  # from `Hash#merge!(nil)`.
  class EmptyConfigurationError < StandardError; end

  extend YmlReader
  extend FigNewton::Missing

  class << self
    attr_accessor :yml

    def default_directory
      'config/environments'
    end

    # Overrides YmlReader#load to check each document before merging it.
    # yml_reader 0.7 offers no hook for this, so the loop is duplicated here;
    # delete this override if the dependency is replaced or learns to skip an
    # empty document itself.
    def load(filename)
      files = filename.include?(',') ? filename.split(',') : [filename]
      self.yml = files.inject({}) do |merged, file|
        merged.merge!(read_document(file))
      end
    end

    private

    def read_document(file)
      path = "#{yml_directory}/#{file}"
      document = ::YAML.load(ERB.new(File.read(path)).result(binding))
      raise EmptyConfigurationError, "#{path} is empty" if document.nil?

      document
    end
  end
end
