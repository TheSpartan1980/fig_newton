# frozen_string_literal: true

require 'spec_helper'
require 'fileutils'
require 'socket'
require 'tmpdir'

RSpec.describe FigNewton do
  describe '.default_directory' do
    it 'returns config/environments' do
      expect(described_class.default_directory).to eq('config/environments')
    end
  end

  describe '.yml_directory' do
    after do
      described_class.yml_directory = nil
    end

    it 'can be set and read' do
      described_class.yml_directory = 'config/yaml'
      expect(described_class.yml_directory).to eq('config/yaml')
    end
  end

  describe '.yml' do
    it 'can be set and read' do
      described_class.yml = { 'key' => 'value' }
      expect(described_class.yml).to eq('key' => 'value')
    end
  end

  describe 'full integration' do
    before do
      described_class.yml_directory = 'config/yaml'
    end

    after do
      described_class.yml_directory = nil
      described_class.yml = nil
    end

    it 'loads a file and retrieves a value' do
      described_class.load('test_config.yml')
      expect(described_class.base_url).to eq('http://cheezyworld.com')
    end
  end

  describe 'configuration fallbacks' do
    let(:config_dir) { Dir.mktmpdir }

    before do
      allow(Socket).to receive(:gethostname).and_return('testhost')
      described_class.yml_directory = config_dir
      described_class.yml = nil
    end

    after do
      described_class.yml_directory = nil
      described_class.yml = nil
      ENV.delete('FIG_NEWTON_FILE')
      FileUtils.remove_entry(config_dir)
    end

    it 'raises when the directory has no configuration file at all' do
      expect { described_class.some_key }.to raise_error(Errno::ENOENT)
    end

    it 'falls back to default.yml when no other file matches' do
      File.write(File.join(config_dir, 'default.yml'), "from_default: fallback\n")

      expect(described_class.from_default).to eq('fallback')
    end

    it 'falls back to default.yml when FIG_NEWTON_FILE is empty' do
      File.write(File.join(config_dir, 'empty.yml'), '')
      File.write(File.join(config_dir, 'default.yml'), "from_default: fallback\n")
      ENV['FIG_NEWTON_FILE'] = 'empty.yml'

      expect(described_class.from_default).to eq('fallback')
    end

    it 'falls back to default.yml when FIG_NEWTON_FILE is only whitespace' do
      File.write(File.join(config_dir, 'blank.yml'), "  \n\n")
      File.write(File.join(config_dir, 'default.yml'), "from_default: fallback\n")
      ENV['FIG_NEWTON_FILE'] = 'blank.yml'

      expect(described_class.from_default).to eq('fallback')
    end

    it 'falls back to default.yml when the hostname file is empty' do
      File.write(File.join(config_dir, 'testhost.yml'), '')
      File.write(File.join(config_dir, 'default.yml'), "from_default: fallback\n")

      expect(described_class.from_default).to eq('fallback')
    end

    it 'raises for invalid YAML in FIG_NEWTON_FILE' do
      File.write(File.join(config_dir, 'broken.yml'), "a: [unclosed\n")
      ENV['FIG_NEWTON_FILE'] = 'broken.yml'

      expect { described_class.some_key }.to raise_error(Psych::SyntaxError)
    end

    it 'raises for invalid YAML in the hostname file' do
      File.write(File.join(config_dir, 'testhost.yml'), "a: [unclosed\n")

      expect { described_class.some_key }.to raise_error(Psych::SyntaxError)
    end
  end
end
