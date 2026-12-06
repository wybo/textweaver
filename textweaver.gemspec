# frozen_string_literal: true

require_relative "lib/text_weaver/version"

Gem::Specification.new do |spec|
  spec.name = "textweaver"
  spec.version = TextWeaver::VERSION
  spec.authors = ["Wybo Wiersma"]
  spec.email = ["mail@wybowiersma.net"]

  spec.summary = "Weaves tags into a text at given positions"
  spec.description = "Weaves html tags (or really anything) into a text at given opening or " \
                     "closing positions. Inserted tags need to be aligned (that is " \
                     "non-overlapping) in order to be inserted. Opening and closing tags are " \
                     "inserted and kept in order. Inspired by Ted Nelsons project Xanadu."
  spec.homepage = "https://github.com/wybo/textweaver"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/master/CHANGELOG"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]
end
