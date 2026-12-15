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

  def bibliography(site)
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
  end

  def pages(site)
    docs = {}
    Dir.glob("**/*.html", base: site.dest).each do |path|
      next if path.start_with?("assets/")
      docs[path] = Nokogiri::HTML.parse(File.read(site.in_dest_dir(path)), nil, "UTF-8")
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
        next if target == "publications/index.html"
        fragment = URI::DEFAULT_PARSER.unescape(uri.fragment)
        next if fragment.empty? || docs[target].css("[id]").any? { |el| el["id"] == fragment }
        raise "Missing anchor in #{path}: #{href}"
      end
      doc.css(".publication-card .links").each do |links|
        check_unique("paper link in #{path}", links.css("a[href]").map { |a| a["href"] })
      end
    end
    Jekyll.logger.info "Lab checks:", "verified #{docs.size} pages and papers.bib"
  end
end

Jekyll::Hooks.register :site, :post_write do |site|
  LabChecks.bibliography(site)
  LabChecks.pages(site)
end
