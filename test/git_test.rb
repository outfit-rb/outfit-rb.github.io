# frozen_string_literal: true

require "test_helper"

class GitTest < Minitest::Test
  include Repositories
  parallelize_me!

  def test_gives_what_git_prints
    assert_equal "true\n", OutfitSite::Git.new(repository).run("rev-parse", "--is-inside-work-tree")
  end

  def test_passes_its_input_to_git
    assert_equal "a\n\nb\n", OutfitSite::Git.new(repository).run("stripspace", input: "a\n\n\n\nb\n")
  end

  def test_stops_when_git_fails
    error = assert_raises(OutfitSite::Error) { OutfitSite::Git.new(repository).run("rev-parse", "nothing") }
    assert_match(/\Agit rev-parse failed in .*: .*nothing/m, error.message)
  end

  def test_stops_git_at_its_time_limit
    slow = repository.tap { git(it, "config", "alias.wait", "!sleep 10") }

    error = assert_raises(OutfitSite::Error) { OutfitSite::Git.new(slow).run("wait", timeout: 0.2) }
    assert_match(/\Agit wait took more than 0.2 seconds in /, error.message)
  end
end
