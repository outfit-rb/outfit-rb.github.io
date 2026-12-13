# frozen_string_literal: true

module OutfitSite
  class Site
    def initialize(folder) = @folder = folder

    # RDoculous writes trunk's pages into trunk/, and a list of versions at the
    # root. No release of RDoculous has the setting that puts trunk's pages at
    # the root, which setdef/RDoculous#109 asks for, so this moves them. Drop
    # this class and use the setting once a release has it.
    def move_trunk_to_root
      trunk = File.join(@folder, "trunk")
      Dir.glob("**/*.html", base: trunk).each { fix_libraries_path(File.join(trunk, it)) }
      FileUtils.rm(File.join(@folder, "index.html"))
      FileUtils.mv(Dir.children(trunk).map { File.join(trunk, it) }, @folder)
      Dir.rmdir(trunk)
    end

    private

    # A page's data-libraries attribute is relative to the page, and RDoculous
    # wrote it for a page one folder deeper, under trunk/. Without trunk/ it
    # climbs one folder above the site's root.
    def fix_libraries_path(page)
      File.binwrite(page, File.binread(page).sub(%r{(<script[^>]*\sdata-libraries=")\.\./}, '\\1'))
    end
  end
end
