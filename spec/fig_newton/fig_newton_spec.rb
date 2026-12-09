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

  describe 'empty documents' do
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

    it 'names the file when an explicitly loaded file is empty' do
      File.write(File.join(config_dir, 'empty.yml'), '')

      expect { described_class.load('empty.yml') }
        .to raise_error(FigNewton::EmptyConfigurationError, /empty\.yml is empty/)
    end

    it 'names default.yml when the fallback file is only whitespace' do
      File.write(File.join(config_dir, 'default.yml'), "  \n\n")

      expect { described_class.some_key }
        .to raise_error(FigNewton::EmptyConfigurationError, /default\.yml is empty/)
    end
  end

  describe 'loading configuration' do
    let(:config_dir) { Dir.mktmpdir }

    before do
      allow(Socket).to receive(:gethostname).and_return('testhost')
      described_class.yml_directory = config_dir
      described_class.yml = nil
    end

    after do
      described_class.yml_directory = nil
      described_class.yml = nil
      FileUtils.remove_entry(config_dir)
    end

    it 'evaluates ERB in a file loaded explicitly' do
      File.write(File.join(config_dir, 'erb.yml'), "computed: <%= 1 + 1 %>\n")

      described_class.load('erb.yml')

      expect(described_class.computed).to eq(2)
    end

    it 'evaluates ERB in the default.yml fallback' do
      File.write(File.join(config_dir, 'default.yml'), "computed: <%= 1 + 1 %>\n")

      expect(described_class.computed).to eq(2)
    end

    it 'evaluates ERB in the hostname file' do
      File.write(File.join(config_dir, 'testhost.yml'), "computed: <%= 1 + 1 %>\n")

      expect(described_class.computed).to eq(2)
    end

    it 'merges multiple files in order, with a later file winning' do
      File.write(File.join(config_dir, 'a.yml'), "shared: from_a\nonly_a: 1\n")
      File.write(File.join(config_dir, 'b.yml'), "shared: from_b\nonly_b: 2\n")

      described_class.load('a.yml,b.yml')

      expect(described_class.yml).to eq('shared' => 'from_b', 'only_a' => 1, 'only_b' => 2)
    end

    it 'inserts a partial with include_yml' do
      File.write(File.join(config_dir, 'shared.yml'), "  alpha: 1\n  beta: 2\n")
      File.write(File.join(config_dir, 'main.yml'), "shared:\n<%= include_yml('shared.yml') %>\n")

      described_class.load('main.yml')

      expect(described_class.shared.to_hash).to eq('alpha' => 1, 'beta' => 2)
    end
  end
end
