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

  private def move_trunk_to_root = OutfitSite::Site.new(@site).move_trunk_to_root
end
