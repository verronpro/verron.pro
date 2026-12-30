# frozen_string_literal: true

# Generates taxonomy landing pages for categories and multi-post tags.
# GitHub Pages never allowed custom plugins; with Jekyll 4 on our own Actions
# build we can derive them directly from the post collection instead of
# hand-maintaining index pages or shipping ~130 single-post tag pages.
module Verron
  class TopicArchives < Jekyll::Generator
    safe true
    priority :low

    MIN_TAG_POSTS = 2

    def generate(site)
      %w[tags categories].each do |type|
        groups = type == "tags" ? site.tags : site.categories
        min_posts = type == "tags" ? MIN_TAG_POSTS : 1
        entries = sorted_entries(groups, min_posts)
        generate_topic_pages(site, type, entries)
        generate_index_page(site, type, groups, entries)
      end
    end

    private

    def sorted_entries(groups, min_posts)
      groups.map do |name, posts|
        published = posts.reject { |post| post.data["draft"] }
        [name, published.sort_by(&:date).reverse]
      end
        .reject { |_, posts| posts.size < min_posts }
        .sort_by { |name, posts| [-posts.size, name.downcase] }
    end

    def slugify(name)
      name.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
    end

    def generate_topic_pages(site, type, entries)
      entries.each do |name, posts|
        slug = slugify(name)
        page = TopicPage.new(site, "#{type}/#{slug}", {
          "layout" => "topic",
          "permalink" => "/#{type}/#{slug}/",
          "title" => "#{name} · #{type == 'tags' ? 'Tag' : 'Category'}",
          "description" => "Articles on Caring Coder #{type == 'tags' ? 'tagged' : 'in category'} '#{name}' (#{posts.size}).",
          "topic_name" => name,
          "topic_type" => type,
          "topic_posts" => posts,
        })
        site.pages << page
      end
    end

    def generate_index_page(site, type, groups, entries)
      available = entries.to_h
      chips = groups.map do |name, posts|
        published = posts.reject { |post| post.data["draft"] }
        { "name" => name, "count" => published.size, "url" => available.key?(name) ? "/#{type}/#{slugify(name)}/" : nil }
      end
        .sort_by { |item| [-item["count"], item["name"].downcase] }

      page = TopicPage.new(site, type, {
        "layout" => "topics",
        "permalink" => "/#{type}/",
        "title" => type == "tags" ? "Tags" : "Categories",
        "description" => "Browse Caring Coder articles by #{type}.",
        "topic_type" => type,
        "topic_chips" => chips,
      })
      site.pages << page
    end
  end

  # In-memory page: no source file exists on disk for generated taxonomy pages.
  class TopicPage < Jekyll::Page
    def initialize(site, dir, metadata)
      @site = site
      @base = site.source
      @dir = dir
      @name = "index.html"
      process(@name)
      self.data = metadata
      data.default_proc = proc do |_, key|
        site.frontmatter_defaults.find(relative_path, type, key)
      end
    end

    def read_yaml(*)
      # Nothing to read: metadata is supplied by the generator.
    end
  end
end
