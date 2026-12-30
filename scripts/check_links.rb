#!/usr/bin/env ruby
# frozen_string_literal: true

# Validates internal href/src targets in the built _site directory.
# Uses only the Ruby standard library so it runs on Ruby 4.0 without adding
# native gem dependencies (nokogiri/typhoeus) to the blog build.
#
# Usage: ruby scripts/check_links.rb [_site]

require "set"
require "uri"

root = File.expand_path(ARGV.fetch(0, "_site"))
abort "No site directory at #{root}" unless File.directory?(root)

html_files = Dir.glob(File.join(root, "**", "*.{html,htm}"))
existing = Dir.glob(File.join(root, "**", "*")).select { |path| File.file?(path) }.to_set
anchors = {}

def resolve_target(root, source_file, href)
  path = href.split("#", 2).first.to_s.split("?", 2).first.to_s
  return nil if path.empty?

  path = URI.decode_www_form_component(path)
  candidate = path.start_with?("/") ? File.join(root, path) : File.expand_path(path, File.dirname(source_file))
  return nil unless candidate.start_with?(root)

  return candidate if File.file?(candidate)
  return File.join(candidate, "index.html") if File.file?(File.join(candidate, "index.html"))
  return "#{candidate}.html" if File.file?("#{candidate}.html")

  candidate
end

def page_anchors(path)
  File.read(path, encoding: "UTF-8").scan(/\b(?:id|name)="([^"]+)"/).flatten.to_set
end

broken = []
html_files.each do |file|
  content = File.read(file, encoding: "UTF-8")
    .gsub(%r{<script\b[^>]*>.*?</script>}im, "")
    .gsub(%r{<style\b[^>]*>.*?</style>}im, "")
  content.scan(/\b(?:href|src)="([^"]+)"/).flatten.each do |href|
    href = href.strip
    next if href.empty? || href.match?(/\A(?:https?:|mailto:|tel:|javascript:|data:|\/\/)/i)

    target = resolve_target(root, file, href)
    next if target.nil?

    fragment = href.split("#", 2)[1]
    unless File.file?(target)
      broken << [file, href, "missing file #{target.delete_prefix(root)}"]
      next
    end

    next unless fragment && !fragment.empty? && target.end_with?(".html", ".htm")

    anchors[target] ||= page_anchors(target)
    unless anchors[target].include?(fragment)
      broken << [file, href, "missing anchor ##{fragment}"]
    end
  end
end

if broken.empty?
  puts "Link check passed: #{html_files.size} HTML pages, 0 broken internal links."
else
  warn "Link check failed: #{broken.size} broken internal link(s):"
  broken.first(40).each { |file, href, reason| warn "  #{file.delete_prefix(root)}: #{href} (#{reason})" }
  warn "  ... and #{broken.size - 40} more" if broken.size > 40
  exit 1
end
