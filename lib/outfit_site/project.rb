# frozen_string_literal: true

module OutfitSite
  class Project
    SETTINGS = ".config/rdoculous/config.kdl"

    def initialize(folder) = @folder = folder

    def assemble(docs:, settings:)
      # RDoculous builds the repository it runs in, from the commit HEAD names,
      # and reads its settings from the checkout. outfit-rb/.github's settings
      # are this repository's, so RDoculous runs in a clone of it that holds
      # them, and the docs' checkout stays as it was.
      Git.new(docs).run("clone", "--quiet", "--no-checkout", ".", @folder)
      file = File.join(@folder, SETTINGS)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, File.binread(settings))
    end
  end
end
