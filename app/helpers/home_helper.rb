module HomeHelper
  def product_excerpt(content)
    fragment = Nokogiri::HTML5.fragment(content.to_s)
    fragment.css("script, style").remove
    truncate(fragment.xpath(".//text()").map(&:text).join(" ").squish, length: 100)
  end
end
