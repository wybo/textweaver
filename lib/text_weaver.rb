# frozen_string_literal: true

#--#
# Copyright: (c) 2006-2026 Wybo Wiersma <mail@wybowiersma.net>
#
# MIT Licensed
#++#

require_relative "text_weaver/version"
require_relative "text_weaver/error"
require_relative "text_weaver/insert_position"

# TextWeaver allows one to insert tags in a running text.
#
# Openings are added before the given character-position, while closings
# are added after the given character-position.
#
# You should only add stuff to the weaver via add_opening and add_closing.
class TextWeaver
  attr_accessor :text

  # Initializes a new TextWeaver.
  def initialize(text)
    @text = text
    clear
  end

  # Increases the set-counter...
  #
  # (the thing that keeps tag-types apart)
  def next_set = @set += 1

  # Adds an opening-tag to the weaver.
  #
  # Sets make sure that different kinds of tags are kept together (opening-
  # and closing-tags in order). If <b></b> are set 1, and <i></i> set 2,
  # then overlapping <b>'s and <i>'s are kept in order, so
  # <b>the <i>cow</i></b>, instead of <b>the <i>cow</b></i>).
  def add_opening(position, text) = add(position, @set, text)

  # Adds a closing-tag to the weaver.
  #
  # See add_opening
  def add_closing(position, text) = add(position, -@set, text)

  # Weaves in all stuff added via add_opening and add_closing.
  #
  # Returns the text with everything woven in (the text itself remains
  # unmodified).
  def weave
    @insert_positions.sort.reverse_each.with_object(text.dup) do |insert_position, woven|
      woven.insert(insert_position.position, insert_position.text)
    end
  end

  private

  # Resets the list of things to weave in.
  def clear
    @insert_positions = []
    @set = 1
  end

  def add(position, set, text)
    check_position(position)
    @insert_positions << InsertPosition.new(position, set, text)
    self
  end

  # Sanity-checks the positions
  def check_position(position)
    raise Error.new(position, @set), "Position bigger than the weaver-text" if position > text.size
    raise Error.new(position, @set), "Position is negative" if position.negative?
  end
end
