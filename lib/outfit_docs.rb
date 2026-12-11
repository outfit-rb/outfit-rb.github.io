# frozen_string_literal: true

require "rdoc"

# What Outfit's docs need of RDoc beyond what it does as pinned in the
# Gemfile, so that a page renders on the site as GitHub renders it. Each
# change prepends to one RDoc method, so a move of the pin that changes the
# method shows when the site is built.
module OutfitDocs
  # GitHub keeps underscores in a heading's anchor, and RDoc drops them, so
  # a link such as patches.md#ruby_embed_libruby_path works in one and not
  # the other; this keeps them, as GitHub does.
  module Anchors
    def to_anchor(text)
      anchor = text.downcase.gsub(/[^a-z0-9_ -]/, "").tr(" ", "-")
      anchor.empty? ? super : anchor
    end
  end

  # RDoc's Markdown takes an HTML block from Markdown.pl: a fixed list of
  # tags, each running unparsed to its closing tag, so <details> is escaped
  # and the Markdown inside a <div> is never parsed. GitHub follows
  # CommonMark, whose HTML block of this kind starts at a line that begins
  # with one of these tags and ends at the first blank line, so the Markdown
  # after it is parsed. This is that rule, tried before RDoc's own.
  module HtmlBlocks
    TAGS = %w[
      address article aside base basefont blockquote body caption center col
      colgroup dd details dialog dir div dl dt fieldset figcaption figure footer
      form frame frameset h1 h2 h3 h4 h5 h6 head header hr html iframe legend li
      link main menu menuitem nav noframes ol optgroup option p param search
      section summary table tbody td tfoot th thead title tr track ul
    ].freeze
    START = %r{\G {0,3}</?(?:#{TAGS.join("|")})(?=[ \t>]|/>|\n|\z)}i
    END_OF_BLOCK = /\n[ \t]*(?:\n|\z)/

    def _HtmlBlock
      start = pos
      return super unless START.match?(@string, start)

      self.pos = @string.index(END_OF_BLOCK, start) || @string.size
      text = @string[start...pos]
      nil while _BlankLine()
      @result = (RDoc::Markup::Raw.new(text) if html?)
      true
    end
  end
end

RDoc::Text.singleton_class.prepend(OutfitDocs::Anchors)
RDoc::Markdown.prepend(OutfitDocs::HtmlBlocks)
