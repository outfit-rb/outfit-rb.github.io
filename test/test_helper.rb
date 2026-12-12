# frozen_string_literal: true

require "fileutils"
require "minitest"
require "open3"
require "stringio"
require "tmpdir"
require "outfit_site"

# Git repositories in folders of their own, made for one test and deleted
# after it. Every command sets its identity and dates, so a test runs the same
# under any user's git configuration.
module Repositories
  IDENTITY = {
    "GIT_AUTHOR_NAME" => "Test", "GIT_AUTHOR_EMAIL" => "test@example.com",
    "GIT_COMMITTER_NAME" => "Test", "GIT_COMMITTER_EMAIL" => "test@example.com",
    "GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_NOSYSTEM" => "1"
  }.freeze

  def teardown
    (@folders || []).each { FileUtils.rm_rf(it) }
    super
  end

  def folder
    (@folders ||= []) << Dir.mktmpdir("outfit-site-test")
    @folders.last
  end

  def repository
    folder.tap { git(it, "init", "--quiet", "--initial-branch=trunk") }
  end

  def commit(repository, time, files)
    files.each { |path, text| write(repository, path, text) }
    git(repository, "add", "--all")
    git(repository, "commit", "--quiet", "--allow-empty", "--message", "At #{time}", time:)
    git(repository, "rev-parse", "HEAD").chomp
  end

  def write(repository, path, text)
    full = File.join(repository, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, text)
  end

  def git(repository, *arguments, time: nil)
    dates = time ? { "GIT_AUTHOR_DATE" => time, "GIT_COMMITTER_DATE" => time } : {}
    output, error, status = Open3.capture3(IDENTITY.merge(dates), "git", "-C", repository, *arguments)
    raise "git #{arguments.join(" ")}: #{error}" unless status.success?

    output
  end
end
