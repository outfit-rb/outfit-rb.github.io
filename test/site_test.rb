# frozen_string_literal: true

require "test_helper"

class SiteTest < Minitest::Test
  include Repositories
  parallelize_me!

  def setup
    @site = folder
    write(@site, "index.html", "<p>the list of versions</p>")
    write(@site, "trunk/index.html", "<p>the main page</p>")
    write(@site, "trunk/rdoculous.css", "body {}")
    write(@site, "trunk/docs/how-to/install_md.html", "<p>install</p>")
  end

  def test_puts_each_page_of_trunk_at_its_path_under_the_root
    move_trunk_to_root

    assert_equal "<p>install</p>", File.read(File.join(@site, "docs/how-to/install_md.html"))
    assert_equal "body {}", File.read(File.join(@site, "rdoculous.css"))
  end

  def test_makes_the_main_page_of_trunk_the_root_page
    move_trunk_to_root

    assert_equal "<p>the main page</p>", File.read(File.join(@site, "index.html"))
  end

  def test_leaves_no_trunk_folder
    move_trunk_to_root

    refute_path_exists File.join(@site, "trunk")
  end

  def test_leaves_the_other_versions_where_they_are
    write(@site, "v1.0/index.html", "<p>the main page of 1.0</p>")

    move_trunk_to_root

    assert_equal "<p>the main page of 1.0</p>", File.read(File.join(@site, "v1.0/index.html"))
  end

  def test_names_the_libraries_of_the_main_page_from_the_root
    write(@site, "trunk/index.html", script("../libraries"))

    move_trunk_to_root

    assert_equal script("libraries"), File.read(File.join(@site, "index.html"))
  end

  def test_names_the_libraries_of_a_page_from_where_it_is_now
    write(@site, "trunk/docs/how-to/install_md.html", script("../../../libraries"))

    move_trunk_to_root

    assert_equal script("../../libraries"), File.read(File.join(@site, "docs/how-to/install_md.html"))
  end

  def test_leaves_the_libraries_of_the_other_versions_pages_as_they_are
    write(@site, "latest/docs/install_md.html", script("../../libraries"))

    move_trunk_to_root

    assert_equal script("../../libraries"), File.read(File.join(@site, "latest/docs/install_md.html"))
  end

  def test_changes_only_the_libraries_path_of_a_page
    text = %(<a href="../../index.html">home</a>\n#{script("../../../libraries")}<p>data-libraries="../</p>\n)
    write(@site, "trunk/docs/how-to/install_md.html", text)

    move_trunk_to_root

    assert_equal text.sub("../../../libraries", "../../libraries"),
                 File.read(File.join(@site, "docs/how-to/install_md.html"))
  end

  private def script(libraries) = %(<script src="rdoculous.js" data-libraries="#{libraries}" defer></script>\n)

  private def move_trunk_to_root = OutfitSite::Site.new(@site).move_trunk_to_root
end
