# frozen_string_literal: true

require 'spec_helper'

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
end
