source "https://rubygems.org"

# Own the Jekyll version instead of the github-pages gem's frozen Jekyll 3.10 pin.
gem "jekyll", "~> 4.4"
gem "jekyll-feed", "~> 0.17"
gem "jekyll-sitemap", "~> 1.4"
gem "jekyll-last-modified-at", "~> 1.3"

# Ruby 3.4+ / 4.x demoted logger and bigdecimal from default gems; Liquid 4.0.4
# requires bigdecimal without declaring it, so list both explicitly.
gem "bigdecimal", "~> 4.0"
gem "logger", "~> 1.7"

platforms :windows, :jruby do
  gem "tzinfo", ">= 1", "< 3"
  gem "tzinfo-data"
end
