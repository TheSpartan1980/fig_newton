# frozen_string_literal: true

require_relative 'missing'

module FigNewton
  # Wraps a nested hash so its keys can be read as methods.
  class Node
    include FigNewton::Missing

    def initialize(yml)
      @yml = yml
    end

    def to_hash
      @yml
    end
  end
end
