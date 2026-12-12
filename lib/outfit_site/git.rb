# frozen_string_literal: true

module OutfitSite
  class Git
    def initialize(folder) = @folder = folder

    def run(*arguments)
      output, error, status = Open3.capture3("git", "-C", @folder, *arguments)
      raise Error, "git #{arguments.first} failed in #{@folder}: #{error.strip}" unless status.success?

      output
    end
  end
end
