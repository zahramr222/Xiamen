module HomeHelper
  def product_excerpt(content)
    truncate(product_plain_text(content), length: 100)
  end

  def product_plain_text(content)
    fragment = Nokogiri::HTML5.fragment(content.to_s)
    fragment.css("script, style").remove
    fragment.xpath(".//text()").map(&:text).join(" ").squish
  end
end
