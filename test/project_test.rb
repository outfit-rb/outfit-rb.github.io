# frozen_string_literal: true

require "test_helper"

class ProjectTest < Minitest::Test
  include Repositories
  parallelize_me!

  def setup
    @docs = repository
    @settings = File.join(folder, "config.kdl").tap { File.write(it, %(name "Outfit"\n)) }
  end

  def test_holds_the_docs_as_they_are_in_the_checkout
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Committed\n")
    write(@docs, "docs/guide.md", "# Changed\n")
    write(@docs, "docs/draft.md", "# Not yet committed\n")

    project = assemble

    assert_equal "# Changed\n", read(project, "docs/guide.md")
    assert_equal "# Not yet committed\n", read(project, "docs/draft.md")
  end

  def test_leaves_out_a_file_deleted_from_the_checkout
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n", "docs/old.md" => "# Old\n")
    File.delete(File.join(@docs, "docs", "old.md"))

    refute File.exist?(File.join(assemble, "docs", "old.md"))
  end

  def test_leaves_out_a_file_git_ignores
    commit(@docs, "2026-01-01T00:00:00Z", ".gitignore" => "notes.md\n")
    write(@docs, "notes.md", "# Private\n")

    refute File.exist?(File.join(assemble, "notes.md"))
  end

  def test_leaves_out_a_symbolic_link
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    File.symlink(@settings, File.join(@docs, "docs", "elsewhere.md"))

    refute File.exist?(File.join(assemble, "docs", "elsewhere.md"))
  end

  def test_shows_the_profile_as_the_readme
    commit(@docs, "2026-01-01T00:00:00Z", "profile/README.md" => "# Outfit\n")
    write(@docs, "profile/README.md", "# Outfit, changed\n")

    assert_equal "# Outfit, changed\n", read(assemble, "README.md")
  end

  def test_has_no_readme_without_a_profile
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")

    refute File.exist?(File.join(assemble, "README.md"))
  end

  def test_holds_the_settings
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")

    assert_equal %(name "Outfit"\n), read(assemble, ".config/rdoculous/config.kdl")
  end

  private def assemble
    File.join(folder, "project").tap do
      OutfitSite::Project.new(it).assemble(docs: @docs, settings: @settings)
    end
  end

  private def read(project, path) = File.read(File.join(project, path))
end
