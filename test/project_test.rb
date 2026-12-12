# frozen_string_literal: true

require "test_helper"

class ProjectTest < Minitest::Test
  include Repositories
  parallelize_me!

  def setup
    @docs = repository
    @builds = repository
    @err = StringIO.new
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

  def test_tags_the_docs_as_they_stood_at_each_release
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# First\n", "profile/README.md" => "# Outfit 1\n")
    commit(@docs, "2026-01-03T00:00:00Z", "docs/guide.md" => "# Second\n", "profile/README.md" => "# Outfit 2\n")
    commit(@builds, "2026-01-02T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    git(@builds, "tag", "v1.0.0")

    project = assemble

    assert_equal "# First\n", git(project, "show", "v1.0.0:docs/guide.md")
    assert_equal "# Outfit 1\n", git(project, "show", "v1.0.0:README.md")
  end

  def test_dates_an_annotated_release_by_its_tag
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# First\n")
    commit(@builds, "2026-01-02T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    commit(@docs, "2026-01-03T00:00:00Z", "docs/guide.md" => "# Second\n")
    git(@builds, "tag", "--annotate", "--message", "1.0.0", "v1.0.0", time: "2026-01-04T00:00:00Z")

    assert_equal "# Second\n", git(assemble, "show", "v1.0.0:docs/guide.md")
  end

  def test_shows_the_profile_in_place_of_a_release_s_own_readme
    commit(@docs, "2026-01-01T00:00:00Z", "README.md" => "# Repository\n", "profile/README.md" => "# Outfit\n")
    commit(@builds, "2026-01-02T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    git(@builds, "tag", "v1.0.0")

    assert_equal "# Outfit\n", git(assemble, "show", "v1.0.0:README.md")
  end

  def test_gives_a_release_without_a_profile_no_readme
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    commit(@builds, "2026-01-02T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    git(@builds, "tag", "v1.0.0")

    refute_includes git(assemble, "ls-tree", "--name-only", "v1.0.0"), "README.md"
  end

  def test_skips_a_release_older_than_the_docs
    commit(@builds, "2026-01-01T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    git(@builds, "tag", "v1.0.0")
    commit(@docs, "2026-01-02T00:00:00Z", "docs/guide.md" => "# Guide\n")

    assert_equal "", git(assemble, "tag", "--list")
  end

  def test_skips_a_tag_that_names_no_release
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    commit(@builds, "2026-01-02T00:00:00Z", "CHANGELOG.md" => "1.0.0\n")
    git(@builds, "tag", "v1.0.0-rc.1")
    git(@builds, "tag", "v1.0.0")

    assert_equal "v1.0.0\n", git(assemble, "tag", "--list")
  end

  def test_stops_without_the_docs_history
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# First\n")
    commit(@docs, "2026-01-02T00:00:00Z", "docs/guide.md" => "# Second\n")
    @docs = folder.tap { git(it, "clone", "--quiet", "--depth", "1", "file://#{@docs}", ".") }

    error = assert_raises(OutfitSite::Error) { assemble }
    assert_equal "#{@docs} holds only part of its history, so the docs of a release can't be found in it", error.message
  end

  def test_says_where_it_reads_the_releases_from
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    assemble

    assert_equal "bin/site: reading the release tags of #{@builds}\n", @err.string
  end

  def test_stops_when_the_releases_cannot_be_read
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    @builds = File.join(folder, "missing")

    error = assert_raises(OutfitSite::Error) { assemble }
    assert_match(/\Agit fetch failed in .*: fatal: .*missing/m, error.message)
  end

  private def assemble
    File.join(folder, "project").tap do
      OutfitSite::Project.new(it).assemble(docs: @docs, settings: @settings, builds: @builds, err: @err)
    end
  end

  private def read(project, path) = File.read(File.join(project, path))
end
