# frozen_string_literal: true

require 'yaml'
require 'socket'
require 'erb'

module FigNewton
  # Resolves configuration keys through method_missing.
  module Missing
    def method_missing(*args, &block)
      read_file unless @yml
      m = args.first
      value = @yml[m.to_s]
      value = args[1] if value.nil?
      value = block.call(m.to_s) if value.nil? && block
      super if value.nil?
      value = FigNewton::Node.new(value) unless type_known? value
      value
    end

    def read_file
      @yml = nil
      @yml = read_environment_file if ENV['FIG_NEWTON_FILE']
      @yml ||= read_hostname_file
      FigNewton.load('default.yml') if @yml.nil?
    end

    private

    def read_environment_file
      path = "#{yml_directory}/#{ENV.fetch('FIG_NEWTON_FILE', nil)}"
      ::YAML.load(ERB.new(File.read(path)).result(binding))
    end

    def read_hostname_file
      path = "#{yml_directory}/#{Socket.gethostname}.yml"
      ::YAML.load(ERB.new(File.read(path)).result(binding)) if File.exist? path
    end

    def type_known?(value)
      known_types = [String, Integer, TrueClass, FalseClass, Symbol, Float, Array]
      known_types.any? { |type| value.is_a? type }
    end
  end
end
