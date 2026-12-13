# frozen_string_literal: true

require "fileutils"
require "open3"

module OutfitSite
  class Error < StandardError; end
end

require_relative "outfit_site/git"
require_relative "outfit_site/project"
require_relative "outfit_site/site"
