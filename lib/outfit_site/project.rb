# frozen_string_literal: true

module OutfitSite
  class Project
    PROFILE = "profile/README.md"
    SETTINGS = ".config/rdoculous/config.kdl"
    RELEASE = /\Av\d+\.\d+\.\d+\z/
    IDENTITY = {
      "GIT_AUTHOR_NAME" => "bin/site", "GIT_AUTHOR_EMAIL" => "bin/site@outfit-rb.github.io",
      "GIT_COMMITTER_NAME" => "bin/site", "GIT_COMMITTER_EMAIL" => "bin/site@outfit-rb.github.io"
    }.freeze

    def initialize(folder)
      @folder = folder
      @git = Git.new(folder)
    end

    def assemble(docs:, settings:, builds:, err:)
      # RDoculous builds the repository it runs in, from that repository's own
      # files and settings, and takes its main page from a README at the root.
      # outfit-rb/.github has its README for GitHub in profile/, and its
      # settings are this repository's, so RDoculous runs in a clone of it
      # that holds both, and the docs' checkout stays as it was.
      Git.new(docs).run("clone", "--quiet", "--no-checkout", ".", @folder)
      take_files(docs)
      take_profile
      write(SETTINGS, File.binread(settings))
      tag_releases(docs, builds, err)
    end

    private def tag_releases(docs, builds, err)
      # The docs describe outfit-rb/builds, whose releases RDoculous can't see
      # from here, and outfit-rb/.github has no tags. A release's docs are
      # outfit-rb/.github's as they stood when outfit-rb/builds made the
      # release: at its tag's date, or, for a tag without one, its commit's,
      # which is git's creatordate. Each gets a tag in the clone, which nobody
      # pushes, for RDoculous to build.
      raise Error, "#{docs} holds only part of its history, so the docs of a release can't be found in it" if shallow?

      err.puts "bin/site: reading the release tags of #{builds}"
      @git.run("fetch", "--quiet", "--no-tags", builds, "+refs/tags/v*:refs/releases/v*", timeout: 120)
      releases = @git.run("for-each-ref", "--format=%(refname:lstrip=2) %(creatordate:iso-strict)", "refs/releases")
      releases.each_line(chomp: true).map(&:split).each do |tag, date|
        commit = @git.run("rev-list", "-1", "--before=#{date}", "HEAD").chomp
        @git.run("tag", tag, with_profile(commit)) if RELEASE.match?(tag) && !commit.empty?
      end
    end

    private def shallow? = @git.run("rev-parse", "--is-shallow-repository") == "true\n"

    private def with_profile(commit)
      entries = @git.run("ls-tree", "-z", commit).split("\0").reject { it.end_with?("\tREADME.md") }
      profile = @git.run("ls-tree", "-z", commit, "--", PROFILE).delete_suffix("\0")
      entries << profile.sub("\t#{PROFILE}", "\tREADME.md") unless profile.empty?
      tree = @git.run("mktree", "-z", input: entries.map { "#{it}\0" }.join).chomp
      @git.run("commit-tree", "--no-gpg-sign", "-p", commit, "-m", "Show #{PROFILE} as README.md", tree, env: IDENTITY).chomp
    end

    private def take_files(docs)
      # The clone's checkout is the docs' working files, uncommitted changes
      # included, since RDoculous builds trunk from a checkout as it is. A
      # symbolic link could lead anywhere on the computer, so it stays out.
      Git.new(docs).run("ls-files", "-z", "--cached", "--others", "--exclude-standard").split("\0").each do |path|
        file = File.join(docs, path)
        write(path, File.binread(file)) if File.lstat(file).file?
      rescue Errno::ENOENT
        next
      end
    end

    private def take_profile
      profile = File.join(@folder, PROFILE)
      write("README.md", File.binread(profile)) if File.file?(profile)
    end

    private def write(path, contents)
      file = File.join(@folder, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, contents)
    end
  end
end
