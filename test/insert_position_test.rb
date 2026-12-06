# frozen_string_literal: true

require_relative "test_helper"

class InsertPositionTest < Minitest::Test
  ### Initialization

  def test_initialize
    i_p = TextWeaver::InsertPosition.new(10, 2, "mooo")

    assert_equal 10, i_p.position
    assert_equal 2, i_p.set
    assert_equal "mooo", i_p.text
  end

  ### Methods

  def test_compare
    # positions
    assert_operator TextWeaver::InsertPosition.new(10, 2, "a"), :>, TextWeaver::InsertPosition.new(9, 2, "a")
    assert_operator TextWeaver::InsertPosition.new(9, 2, "a"), :<, TextWeaver::InsertPosition.new(10, 2, "a")

    # sets
    assert_operator TextWeaver::InsertPosition.new(0, 2, "a"), :>, TextWeaver::InsertPosition.new(0, 1, "a")
    assert_operator TextWeaver::InsertPosition.new(0, 1, "a"), :<, TextWeaver::InsertPosition.new(0, 2, "a")
  end

  def test_exceptions
    assert_raises(TextWeaver::Error) do
      TextWeaver::InsertPosition.new(-1, 2, "a")
    end

    assert_raises(TextWeaver::Error) do
      TextWeaver::InsertPosition.new(10, 2, "a") > TextWeaver::InsertPosition.new(10, 2, "b")
    end
  end

  ### Edge cases

  def test_is_immutable
    i_p = TextWeaver::InsertPosition.new(10, 2, "mooo")

    assert_predicate i_p, :frozen?
    refute_respond_to i_p, :position=
    assert_equal TextWeaver::InsertPosition.new(11, 2, "mooo"), i_p.with(position: 11)
  end

  def test_keyword_initialization
    i_p = TextWeaver::InsertPosition.new(position: 0, set: -1, text: "a")

    assert_equal 0, i_p.position
    assert_equal(-1, i_p.set)
    assert_raises(ArgumentError) { TextWeaver::InsertPosition.new(1, 2) }
  end

  def test_sorting
    a = TextWeaver::InsertPosition.new(0, 1, "a")
    b = TextWeaver::InsertPosition.new(0, -1, "b")
    c = TextWeaver::InsertPosition.new(5, -2, "c")
    d = TextWeaver::InsertPosition.new(5, -1, "d")

    assert_equal [b, a, c, d], [d, a, c, b].sort
    assert_equal b, [d, a, c, b].min
    assert a.between?(b, c)
  end

  def test_equality
    i_p = TextWeaver::InsertPosition.new(1, 2, "a")

    refute_equal i_p, TextWeaver::InsertPosition.new(2, 2, "a")
    assert_equal i_p, TextWeaver::InsertPosition.new(1, 2, "a")
    refute_equal i_p, TextWeaver::InsertPosition.new(1, 2, "b")
    refute_equal i_p, [1, 2, "a"]
    # but they cannot be ordered
    assert_raises(TextWeaver::Error) { i_p <=> TextWeaver::InsertPosition.new(1, 2, "b") }
  end

  def test_exception_details
    error = assert_raises(TextWeaver::Error) { TextWeaver::InsertPosition.new(-3, 2, "a") }

    assert_equal(-3, error.position)
    assert_equal 2, error.set
    assert_equal "Tried to create a negative InsertPosition: -3, set: 2", error.message
  end
end
