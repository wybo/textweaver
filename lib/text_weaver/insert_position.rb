# frozen_string_literal: true

class TextWeaver
  # InsertPositions point to a position in a text, at which some other text
  # is to be inserted.
  #
  # Sets are used for keeping different kinds of tags apart. Openings have
  # positive sets, closings negative ones.
  InsertPosition = Data.define(:position, :set, :text) do
    include Comparable

    def initialize(position:, set:, text:)
      raise Error.new(position, set), "Tried to create a negative InsertPosition" if position.negative?

      super
    end

    # First the positions are compared.
    #
    #     position 1 < position 4
    #
    # If those are equal the sets are compared.
    #
    #     set -2 < set -1
    #
    # If the sets are also equal, a TextWeaver::Error is raised, as things
    # in the same set cannot be inserted at the same position.
    def <=>(other)
      comparison = (position <=> other.position).nonzero? || (set <=> other.set)
      raise Error.new(position, set), "Overlap between same set of InsertPositions" if comparison.zero?

      comparison
    end

    # Equal if the position, set and text are all equal.
    def ==(other) = eql?(other)
  end
end
