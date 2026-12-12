# frozen_string_literal: true

require "test_helper"

class GitTest < Minitest::Test
  include Repositories
  parallelize_me!

  def test_gives_what_git_prints
    assert_equal "true\n", OutfitSite::Git.new(repository).run("rev-parse", "--is-inside-work-tree")
  end

  def test_stops_when_git_fails
    error = assert_raises(OutfitSite::Error) { OutfitSite::Git.new(repository).run("rev-parse", "nothing") }
    assert_match(/\Agit rev-parse failed in .*: .*nothing/m, error.message)
  end
end
