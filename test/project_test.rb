# frozen_string_literal: true

require "test_helper"

class ProjectTest < Minitest::Test
  include Repositories
  parallelize_me!

  def setup
    @docs = repository
    @settings = File.join(folder, "config.kdl").tap { File.write(it, %(name "Outfit"\n)) }
  end

  def test_holds_the_docs_as_committed
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Committed\n")
    write(@docs, "docs/guide.md", "# Changed\n")
    write(@docs, "docs/draft.md", "# Not yet committed\n")

    project = assemble

    assert_equal "# Committed\n", git(project, "show", "HEAD:docs/guide.md")
    assert_empty git(project, "ls-tree", "--name-only", "HEAD", "docs/draft.md")
  end

  def test_writes_no_file_but_the_settings
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n", "profile/README.md" => "# Outfit\n")
    write(@docs, "docs/draft.md", "# Not yet committed\n")

    assert_equal %w[.config .git], Dir.children(assemble).sort
  end

  def test_holds_the_commit_the_docs_are_at
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    head = commit(@docs, "2026-01-02T00:00:00Z", "docs/guide.md" => "# Guide, again\n")

    assert_equal head, git(assemble, "rev-parse", "HEAD").chomp
  end

  def test_holds_the_settings
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")

    assert_equal %(name "Outfit"\n), File.read(File.join(assemble, ".config/rdoculous/config.kdl"))
  end

  def test_changes_nothing_in_the_docs
    commit(@docs, "2026-01-01T00:00:00Z", "docs/guide.md" => "# Guide\n")
    write(@docs, "docs/draft.md", "# Not yet committed\n")

    assemble

    assert_equal "?? docs/draft.md\n", git(@docs, "status", "--porcelain")
  end

  private def assemble
    File.join(folder, "project").tap do
      OutfitSite::Project.new(it).assemble(docs: @docs, settings: @settings)
    end
  end
end
