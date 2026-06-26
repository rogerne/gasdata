class CatalogueSearch
  def initialize(catalogue)
    @entries = catalogue.fetch("catalogueEntries", [])
  end

  def search(query)
    search_text = query.downcase.strip

    @entries.select do |entry|
      entry["name"].to_s.downcase.include?(search_text)
    end
  end
end