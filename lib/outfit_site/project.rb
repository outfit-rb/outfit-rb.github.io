# frozen_string_literal: true

module OutfitSite
  class Project
    PROFILE = "profile/README.md"
    SETTINGS = ".config/rdoculous/config.kdl"

    def initialize(folder) = @folder = folder

    def assemble(docs:, settings:)
      # RDoculous builds the repository it runs in, from that repository's own
      # files and settings, and takes its main page from a README at the root.
      # outfit-rb/.github has its README for GitHub in profile/, and its
      # settings are this repository's, so RDoculous runs in a clone of it
      # that holds both, and the docs' checkout stays as it was.
      Git.new(docs).run("clone", "--quiet", "--no-checkout", ".", @folder)
      take_files(docs)
      take_profile
      write(SETTINGS, File.binread(settings))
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
