module SpecificationsHelper
  ROW_LABELS = [ "Property", "Characteristic", "Grade", "Code", "Thickener", "MC Designation", "RC Designation" ].freeze
  SPECIFICATION_TAGS = %w[
    p br strong b em i u ul ol li h2 h3 h4 h5 a blockquote
    table thead tbody tr th td span div
  ].freeze

  def grade_specification_html(content)
    fragment = Nokogiri::HTML5.fragment(content.to_s)
    tables = fragment.css(".gs-spec .gs-spec-table-wrap > table")
    return safe_content_html(content) if tables.empty?

    fragment.css("[scope]").remove_attr("scope")
    tables.each { |table| mark_specification_headers(table) }
    # Keep generated scope attributes local to specifications.
    sanitize(fragment.to_html, tags: SPECIFICATION_TAGS, attributes: %w[href title target rel class scope])
  end

  private

  def mark_specification_headers(table)
    return if table.at_css("table, [colspan], [rowspan]") || table.xpath("./thead/tr").size != 1

    headings = table.xpath("./thead/tr/th")
    rows = table.xpath("./tbody/tr")
    return if headings.size < 2 || rows.empty? || table.at_xpath("./thead/tr/td")
    return unless rows.all? { |row| row.xpath("./td").size == headings.size && row.xpath("./th").empty? }

    # Each RPO type spans several properties. Both cells identify the measurement.
    labels = headings.first(2).map { |cell| cell.text.squish }
    label_count = labels == [ "RPO Type", "Property" ] ? 2 : 1
    return if label_count == 1 && !ROW_LABELS.include?(labels.first)
    return if headings.size == label_count

    headings.each { |cell| cell["scope"] = "col" }
    rows.each do |row|
      row.xpath("./td").first(label_count).each do |cell|
        cell.name = "th"
        cell["scope"] = "row"
      end
    end
  end
end
