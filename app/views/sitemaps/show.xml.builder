xml.instruct! :xml, version: "1.0", encoding: "UTF-8"

base_url = "https://globalsynergy-co.org"

xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  [
    "#{base_url}/",
    "#{base_url}/about",
    "#{base_url}/supply-chain",
    "#{base_url}/contact",
    "#{base_url}/inquiry",
    "#{base_url}/products",
    "#{base_url}/products/bitumen",
    "#{base_url}/posts",
    "#{base_url}/packings"
  ].each do |url|
    xml.url do
      xml.loc url
    end
  end

  @products.each do |product|
    xml.url do
      xml.loc "#{base_url}#{product_path(product)}"
      xml.lastmod product.updated_at.iso8601
    end
  end

  @grades.each do |grade|
    product = grade.product

    # A single grade named after its product is represented by the product URL.
    next if product && product.single_named_grade&.id == grade.id

    # Use the public nested URL for associated grades; keep unattached grades accessible.
    path = product ? product_grade_path(product, grade) : grade_path(grade)

    xml.url do
      xml.loc "#{base_url}#{path}"
      xml.lastmod grade.updated_at.iso8601
    end
  end

  @packings.each do |packing|
    xml.url do
      xml.loc "#{base_url}#{packing_path(packing)}"
      xml.lastmod packing.updated_at.iso8601
    end
  end

  @posts.each do |post|
    xml.url do
      xml.loc "#{base_url}#{post_path(post)}"
      xml.lastmod post.updated_at.iso8601
    end
  end
end
