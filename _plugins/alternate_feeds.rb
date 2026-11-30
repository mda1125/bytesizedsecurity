# frozen_string_literal: true

require "rexml/document"
require "time"

# GitHub Pages will not emit a real HTTP 301, and an HTML meta-refresh
# (jekyll-redirect-from) is not a feed document, so readers that request
# /atom.xml or /rss.xml need the feed itself.
#
# /atom.xml is rendered from jekyll-feed's own template, the same file
# the plugin renders for /feed.xml, minified with the same regex and
# given the same page data. Entry selection, markup, and the post limit
# therefore stay on that template. The template sets rel=self and <id>
# from page.url, so those two point at /atom.xml. RFC 4287 requires
# rel=self to identify the document being served; pointing it at
# /feed.xml would mean forking the template.
#
# /rss.xml is built from the rendered /feed.xml document after Jekyll
# has finished it. Item order, links, titles, summaries, and full
# content are that document's entries, not a second post query.
#
# /feed.xml itself is left to jekyll-feed. Nothing here writes that path.
module AlternateFeeds
  class PageWithoutAFile < Jekyll::Page
    def read_yaml(*)
      @data ||= {}
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      return if File.exist?(site.in_source_dir("atom.xml"))

      template_path = self.class.jekyll_feed_template_path
      template = File.read(template_path).gsub(JekyllFeed::Generator::MINIFY_REGEX, "")
      page = PageWithoutAFile.new(site, File.dirname(template_path), "", "atom.xml")
      page.content = template
      page.data.merge!(
        "layout"     => nil,
        "sitemap"    => false,
        "xsl"        => File.exist?(site.in_source_dir("feed.xslt.xml")),
        "collection" => "posts",
        "category"   => nil,
        "tags"       => nil
      )
      site.pages << page
    end

    def self.jekyll_feed_template_path
      spec = Gem.loaded_specs["jekyll-feed"]
      raise "jekyll-feed is not loaded; cannot render /atom.xml" unless spec

      path = File.join(spec.full_gem_path, "lib", "jekyll-feed", "feed.xml")
      raise "jekyll-feed template not found at #{path}" unless File.file?(path)

      path
    end
  end

  # Projects the rendered Atom document at /feed.xml into RSS 2.0.
  class RssFeed
    def self.build(atom_xml)
      root = REXML::Document.new(atom_xml).root
      raise "rendered /feed.xml has no <feed> root" unless root&.name == "feed"

      feed_self = link_href(root, "self")
      home = link_href(root, "alternate")
      raise "rendered /feed.xml is missing its rel=self link" if feed_self.to_s.empty?
      raise "rendered /feed.xml is missing its alternate link" if home.to_s.empty?

      rss_self = feed_self.sub(%r{/feed\.xml\z}, "/rss.xml")
      if rss_self == feed_self
        raise "could not derive the /rss.xml self URL from #{feed_self}"
      end

      updated = text_of(root, "updated")
      title = text_of(root, "title").to_s
      description = text_of(root, "subtitle").to_s

      items = []
      root.elements.each { |element| items << element if element.name == "entry" }

      lines = []
      lines << %(<?xml version="1.0" encoding="utf-8"?>)
      lines << %(<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:content="http://purl.org/rss/1.0/modules/content/">)
      lines << "<channel>"
      lines << "<title>#{xml_text(title)}</title>"
      lines << "<link>#{xml_text(home)}</link>"
      lines << "<description>#{xml_text(description)}</description>"
      # Hard-coded because site.lang is unset. Setting it would add
      # xml:lang and hreflang to jekyll-feed's /feed.xml output.
      lines << "<language>en-us</language>"
      lines << %(<atom:link href="#{xml_attr(rss_self)}" rel="self" type="application/rss+xml"/>)
      lines << "<lastBuildDate>#{xml_text(rfc822(updated))}</lastBuildDate>"

      items.each do |entry|
        item_title = text_of(entry, "title").to_s
        link = link_href(entry, "alternate")
        published = text_of(entry, "published")
        raise "Atom entry #{item_title.inspect} is missing its permalink" if link.to_s.empty?
        raise "Atom entry #{item_title.inspect} is missing <published>" if published.to_s.empty?

        lines << "<item>"
        lines << "<title>#{xml_text(item_title)}</title>"
        lines << "<link>#{xml_text(link)}</link>"
        lines << %(<guid isPermaLink="true">#{xml_text(link)}</guid>)
        lines << "<pubDate>#{xml_text(rfc822(published))}</pubDate>"
        lines << "<description>#{cdata(text_of(entry, "summary").to_s)}</description>"
        content = text_of(entry, "content")
        lines << "<content:encoded>#{cdata(content)}</content:encoded>" unless content.nil?
        lines << "</item>"
      end

      lines << "</channel>"
      lines << "</rss>"
      lines.join("\n") + "\n"
    end

    def self.text_of(parent, name)
      element = nil
      parent.elements.each { |child| element = child if child.name == name && element.nil? }
      return nil unless element

      element.texts.map(&:value).join
    end

    def self.link_href(parent, rel)
      parent.elements.each do |element|
        next unless element.name == "link"
        return element.attributes["href"] if element.attributes["rel"] == rel
      end
      nil
    end

    def self.rfc822(xmlschema)
      Time.xmlschema(xmlschema).rfc822
    end

    def self.xml_text(value)
      value.to_s.encode(:xml => :text)
    end

    def self.xml_attr(value)
      value.to_s.encode(:xml => :attr).delete_prefix('"').delete_suffix('"')
    end

    def self.cdata(value)
      "<![CDATA[#{value.to_s.gsub("]]>", "]]]]><![CDATA[>")}]]>"
    end

    private_class_method :text_of, :link_href, :rfc822, :xml_text, :xml_attr, :cdata
  end
end

Jekyll::Hooks.register :site, :post_render do |site|
  next if File.exist?(site.in_source_dir("rss.xml"))

  feed = site.pages.find { |page| page.url == "/feed.xml" }
  raise "jekyll-feed did not render /feed.xml; cannot build /rss.xml" if feed.nil? || feed.output.to_s.empty?

  page = AlternateFeeds::PageWithoutAFile.new(site, site.source, "", "rss.xml")
  page.data.merge!(
    "layout"  => nil,
    "sitemap" => false
  )
  page.output = AlternateFeeds::RssFeed.build(feed.output)
  site.pages << page
end
