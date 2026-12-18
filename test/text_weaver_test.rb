# frozen_string_literal: true

require_relative "test_helper"

class TextWeaverTest < Minitest::Test
  ### Initialization

  def test_initialize
    w = TextWeaver.new("kukadopalala")

    assert_equal "kukadopalala", w.text
  end

  ### Methods

  def test_next_set
    w = TextWeaver.new("abc")
    w.add_opening(1, ";")
    w.next_set
    w.add_opening(1, ":")

    assert_equal "a;:bc", w.weave
  end

  def test_add_opening
    w = TextWeaver.new("abc")
    w.add_opening(1, "1")
    w.next_set
    w.add_opening(1, "2")

    assert_equal "a12bc", w.weave
  end

  def test_add_closing
    w = TextWeaver.new("abc")
    w.add_closing(1, "1")
    w.next_set
    w.add_closing(1, "2")

    assert_equal "a21bc", w.weave
  end

  def test_weave
    # simple
    w = TextWeaver.new("abcde")
    w.add_opening(1, "(")
    w.add_closing(4, ")")
    w.next_set
    w.add_opening(1, "<")
    w.add_closing(4, ">")

    assert_equal "a(<bcd>)e", w.weave

    # side by side
    w2 = TextWeaver.new("abcdef")
    w2.add_opening(1, "(")
    w2.add_closing(3, ")")
    w2.add_opening(3, "<")
    w2.add_closing(5, ">")

    assert_equal "a(bc)<de>f", w2.weave

    # multi weave
    w3 = TextWeaver.new("abcde")
    w3.add_opening(1, "(")
    w3.add_closing(4, ")")

    assert_equal "a(bcd)e", w3.weave

    w3.next_set
    w3.add_opening(1, "<")
    w3.add_closing(4, ">")

    assert_equal "a(<bcd>)e", w3.weave
  end

  def test_exceptions
    w = TextWeaver.new("abc")

    assert_raises(TextWeaver::Error) do
      w.add_closing(-1, "a")
    end

    assert_raises(TextWeaver::Error) do
      w.add_opening(4, "a")
    end
  end

  ### Edge cases

  def test_weave_leaves_the_text_alone_and_is_repeatable
    text = "abcde"
    w = TextWeaver.new(text)
    w.add_opening(1, "(")
    w.add_closing(4, ")")

    assert_equal "a(bcd)e", w.weave
    assert_equal "a(bcd)e", w.weave
    assert_equal "abcde", w.text
    assert_same text, w.text
  end

  def test_weave_without_anything_added
    w = TextWeaver.new("abc")

    assert_equal "abc", w.weave
    refute_same w.text, w.weave
    assert_equal "", TextWeaver.new("").weave
  end

  def test_weave_works_with_frozen_texts
    w = TextWeaver.new("abc")
    w.add_opening(0, "<")

    assert_equal "<abc", w.weave
    refute_predicate w.weave, :frozen?
  end

  def test_weave_at_the_borders
    w = TextWeaver.new("abc")
    w.add_opening(0, "<")
    w.add_closing(3, ">")

    assert_equal "<abc>", w.weave

    empty = TextWeaver.new("")
    empty.add_opening(0, "<")
    empty.add_closing(0, ">")

    assert_equal "><", empty.weave
  end

  def test_weave_nests_sets
    w = TextWeaver.new("the cow")
    w.add_opening(0, "<b>")
    w.add_closing(7, "</b>")
    w.next_set
    w.add_opening(4, "<i>")
    w.add_closing(7, "</i>")
    w.next_set
    w.add_opening(4, "<u>")
    w.add_closing(7, "</u>")

    assert_equal "<b>the <i><u>cow</u></i></b>", w.weave
  end

  def test_closings_come_before_openings_at_the_same_position
    w = TextWeaver.new("abcd")
    w.add_opening(2, "<")
    w.add_closing(2, ">")

    assert_equal "ab><cd", w.weave
  end

  def test_weave_handles_multibyte_characters
    w = TextWeaver.new("日本語のテキスト")
    w.add_opening(3, "「")
    w.add_closing(8, "」")

    assert_equal "日本語「のテキスト」", w.weave
  end

  def test_order_of_adding_does_not_matter
    w = TextWeaver.new("abcdef")
    w.add_closing(5, ">")
    w.add_opening(3, "<")
    w.add_closing(3, ")")
    w.add_opening(1, "(")

    assert_equal "a(bc)<de>f", w.weave
  end

  def test_adding_can_be_chained
    w = TextWeaver.new("abc")

    assert_same w, w.add_opening(1, "(")
    assert_equal "a(b)c", w.add_closing(2, ")").weave
  end

  def test_next_set_returns_the_new_set
    w = TextWeaver.new("abc")

    assert_equal 2, w.next_set
    assert_equal 3, w.next_set
  end

  def test_same_set_at_the_same_position_cannot_be_woven
    w = TextWeaver.new("abc")
    w.add_opening(1, "(")
    w.add_opening(1, "[")

    error = assert_raises(TextWeaver::Error) { w.weave }
    assert_equal 1, error.position
    assert_equal 1, error.set
    assert_equal "Overlap between same set of InsertPositions: 1, set: 1", error.message
  end

  def test_exception_details
    w = TextWeaver.new("abc")
    w.next_set

    error = assert_raises(TextWeaver::Error) { w.add_opening(4, "a") }
    assert_equal 4, error.position
    assert_equal 2, error.set
    assert_equal "Position bigger than the weaver-text: 4, set: 2", error.message
    assert_kind_of StandardError, error

    error = assert_raises(TextWeaver::Error) { w.add_closing(-1, "a") }
    assert_equal "Position is negative: -1, set: 2", error.message

    # nothing was added
    assert_equal "abc", w.weave
  end

  def test_text_can_be_replaced
    w = TextWeaver.new("abc")
    w.add_opening(1, "(")
    w.text = "xyz"

    assert_equal "x(yz", w.weave
  end
end
