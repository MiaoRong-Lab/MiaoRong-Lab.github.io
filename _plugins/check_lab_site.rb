# Validate the same bibliography and output that will be published.
require "bibtex"
require "nokogiri"
require "uri"

module LabChecks
  module_function

  def check_unique(label, values)
    duplicates = values.compact.map { |v| v.to_s.strip.downcase }.tally.select { |_, count| count > 1 }
    raise "Duplicate #{label}: #{duplicates.keys.join(', ')}" unless duplicates.empty?
  end

  def index_papers(site)
    source = File.read(site.in_source_dir("_bibliography/papers.bib")).sub(/\A---\s*---\s*/, "")
    # Check keys before parsing because BibTeX parsers can rename duplicate keys.
    keys = source.scan(/^\s*@(?!string\b|preamble\b|comment\b)\w+\s*[{(]\s*([^,\s]+)\s*,/i).flatten
    check_unique("BibTeX key", keys)
    bib = BibTeX::Bibliography.parse(source)
    entries = bib.entries.values
    unless bib.errors.empty? && entries.size == keys.size && !entries.empty?
      raise "Invalid papers.bib: #{bib.errors.join(', ')} (#{entries.size} entries, #{keys.size} keys)"
    end
    entries.each do |entry|
      %i[title author year].each do |field|
        raise "Missing #{field} in #{entry.key}" if entry[field].to_s.strip.empty?
      end
    end
    check_unique("DOI", entries.filter_map { |entry| entry[:doi]&.to_s&.sub(%r{\Ahttps?://(dx\.)?doi\.org/}i, "") })

    site.data["paper_count"] = entries.size

    # Reuse BibTeX code links so repository cards need no separate DOI list.
    site.data["papers_by_code"] = entries.each_with_object({}) do |entry, index|
      code = entry[:code].to_s.strip.delete_suffix("/").downcase
      doi = entry[:doi].to_s.strip
      next if code.empty? || doi.empty?
      (index[code] ||= []) << { "doi" => doi, "title" => entry[:title].to_s }
    end
  end

  def pages(site)
    docs = {}
    Dir.glob("**/*.html", base: site.dest).each do |path|
      next if path.start_with?("assets/")
      docs[path] = Nokogiri::HTML.parse(File.read(site.in_dest_dir(path)), nil, "UTF-8")
    end
    ["", "people/", "publications/", "repositories/"].each do |section|
      chinese = docs.fetch("#{section}index.html")
      english = docs.fetch("en/#{section}index.html")
      [[chinese, "zh-CN", "/en/"], [english, "en", "/"]].each do |page, lang, other|
        raise "Wrong page language on #{section}" unless page.at_css("html")["lang"] == lang
        unless page.at_css("a.language-link")&.[]("href") == "#{other}#{section}"
          raise "Wrong language switch on #{section}"
        end
        raise "Missing navigation on #{section}" unless page.css("#navbarNav a.nav-link").length == 4
        raise "Missing alternate URLs on #{section}" unless page.css("link[hreflang]").length == 3
      end
      %w[.publication-card .gallery-card .repo-card].each do |selector|
        raise "Translation mismatch in #{section}" if chinese.css(selector).length != english.css(selector).length
      end
    end
    docs.each do |path, doc|
      doc.css("a[href], img[src], script[src], link[rel='stylesheet']").each do |node|
        href = node["href"] || node["src"]
        next if href.to_s.empty? || href.match?(%r{\A(?:[a-z]+:|//)}i)
        uri = URI.join("https://lab.invalid/#{path}", href)
        target = URI::DEFAULT_PARSER.unescape(uri.path).delete_prefix("/")
        target += "index.html" if target.empty? || target.end_with?("/")
        raise "Broken link in #{path}: #{href}" unless File.file?(site.in_dest_dir(target))
        next unless uri.fragment && docs[target]
        # The publications page also accepts author names as fragment filters.
        next if %w[publications/index.html en/publications/index.html].include?(target)
        fragment = URI::DEFAULT_PARSER.unescape(uri.fragment)
        next if fragment.empty? || docs[target].css("[id]").any? { |el| el["id"] == fragment }
        raise "Missing anchor in #{path}: #{href}"
      end
      doc.css(".repo-card").each do |card|
        code = card.at_css(".repo-links a")["href"].downcase
        expected = Array(site.data["papers_by_code"][code]).map { |paper| "https://doi.org/#{paper['doi']}" }
        actual = card.css(".repo-links a").drop(1).map { |link| link["href"] }
        raise "Incorrect paper links for #{code} in #{path}" unless actual == expected
      end
      doc.css(".publication-card .links").each do |links|
        check_unique("paper link in #{path}", links.css("a[href]").map { |a| a["href"] })
      end
    end
    Jekyll.logger.info "Lab checks:", "verified #{docs.size} pages and papers.bib"
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  LabChecks.index_papers(site)
end

Jekyll::Hooks.register :site, :post_write do |site|
  LabChecks.pages(site)
end
