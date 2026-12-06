# frozen_string_literal: true

class TextWeaver
  # This Error is raised if insert-positions err. Carries the offending
  # position and set, which are appended to the message.
  class Error < StandardError
    attr_reader :position, :set

    def initialize(position = nil, set = nil)
      @position = position
      @set = set
      super()
    end

    def message
      position || set ? "#{super}: #{position}, set: #{set}" : super
    end
  end
end
