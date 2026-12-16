require "test_helper"

class XiamenSeoReviewTest < ActionDispatch::IntegrationTest
  include HomeHelper
  include ActionView::Helpers::TextHelper
  include GradeLinksHelper

  test "card strips markup before truncation and escapes text once" do
    source = "<p><strong>Rubber Process Oil</strong> &amp; additives</p><script>bad()</script>"
    assert_equal "Rubber Process Oil &amp; additives", product_excerpt(source)
    assert_equal "&lt;img&gt;", product_excerpt("&lt;img&gt;")
    assert_equal 100, product_excerpt("<p>#{'x' * 120}</p>").length
  end

  test "CRS links use the existing nested public routes" do
    product = Product.new(name: "Emulsion Bitumen", slug: "emulsion-bitumen")
    %w[1 2].each do |number|
      grade = Grade.new(name: "CRS-#{number}", slug: "bitumen-emulsion-crs-#{number}", product: product)
      path = public_grade_path(grade)
      assert_equal "/products/emulsion-bitumen/#{grade.slug}", path
      route = Rails.application.routes.recognize_path(path)
      assert_equal [ "grades", "show", product.slug, grade.slug ], route.values_at(:controller, :action, :product_id, :id)
    end
  end

  test "orphan and same-name single grades use their canonical URLs" do
    assert_equal "/grades/other", public_grade_path(Grade.new(slug: "other"))
    product = Product.new(name: "RPO", slug: "rpo")
    grade = Grade.new(name: "rpo", slug: "rpo", product: product)
    product.define_singleton_method(:single_named_grade) { grade }
    assert_equal "/products/rpo", public_grade_path(grade)
    product.define_singleton_method(:single_named_grade) { nil }
    assert_equal "/products/rpo/rpo", public_grade_path(grade)
  end

  test "guides are limited to the intended products and grade" do
    [ Product.new(slug: "rpo"), Product.new(slug: "base-oil"), Grade.new(slug: "base-oil-sn-500") ].each do |record|
      guide = BuyerGuide.for(record)
      assert_includes 80..160, guide.fetch(:description).length
      assert guide.fetch(:text).present?
    end
    assert_nil BuyerGuide.for(Product.new(slug: "base-oil-sn-500"))
    assert_nil BuyerGuide.for(Grade.new(slug: "rpo"))
  end

  test "replace reviewed copy while allowing subsequent CMS changes" do
    product = Product.new(slug: "rpo")
    guide = BuyerGuide.for(product)
    product.define_singleton_method(:meta_title) { "#{guide.fetch(:previous_title)} | Global Synergy" }
    product.define_singleton_method(:meta_description) { "Later description" }
    assert_equal guide.fetch(:title), BuyerGuide.for(product)[:title]
    assert_equal "Later description", BuyerGuide.for(product)[:description]
    product.define_singleton_method(:meta_title) { "Later title | Global Synergy" }
    assert_equal "Later title", BuyerGuide.for(product)[:title]
    assert_equal guide.fetch(:description), BuyerGuide.for(Product.new(slug: "rpo"))[:description]
  end

  test "supply chain, sitemap, contact details and canonical tags agree" do
    host! "globalsynergy-co.org"
    https!
    get "/sitemap.xml"
    assert_response :success
    urls = Nokogiri::XML(response.body, &:strict).remove_namespaces!.xpath("//loc").map(&:text)
    assert_includes urls, "https://globalsynergy-co.org/supply-chain"
    assert_equal urls.uniq, urls
    assert urls.all? { |url| url.start_with?("https://globalsynergy-co.org/") }
    %w[/ /supply-chain /contact].each do |path|
      get path, params: { utm_source: "test" }
      assert_response :success
      assert_select %Q(link[rel="canonical"][href="https://globalsynergy-co.org#{path}"]), count: 1
      schemas = css_select('script[type="application/ld+json"]').map { |node| JSON.parse(node.text) }
      org = schemas.find { |schema| schema["@type"] == "Organization" }
      assert_equal "+971505128033", org.fetch("telephone")
      assert_equal "info@globalsynergy-co.com", org.fetch("email")
      assert_select 'a[href="tel:+971505128033"]'
      assert_select 'a[href="mailto:info@globalsynergy-co.com"]'
    end
  end

  test "selected legacy paths redirect without changing public destinations" do
    host! "globalsynergy-co.org"
    https!
    {
      "/grades/sn-500" => "/products/base-oil/base-oil-sn-500",
      "/grades/crs-crs1-crs2" => "/posts/crs-1-vs-crs-2-differences-applications-selection",
      "/inquries/new" => "/inquiry"
    }.each do |legacy, target|
      get legacy
      assert_response :moved_permanently
      assert_redirected_to target
    end
  end
end
