# frozen_string_literal: true

module OutfitSite
  class Site
    def initialize(folder) = @folder = folder

    # RDoculous writes trunk's pages into trunk/, and a list of versions at the
    # root. No release of RDoculous has the setting that puts trunk's pages at
    # the root, which setdef/RDoculous#109 asks for, so this moves them. Drop
    # this class and use the setting once a release has it. A moved page keeps
    # the path to libraries/ that it had in trunk/, one folder too high, so a
    # browser reaches libraries/ only because it stops climbing at the root of
    # the domain that serves the site.
    def move_trunk_to_root
      trunk = File.join(@folder, "trunk")
      FileUtils.rm(File.join(@folder, "index.html"))
      FileUtils.mv(Dir.children(trunk).map { File.join(trunk, it) }, @folder)
      Dir.rmdir(trunk)
    end
  end
end
