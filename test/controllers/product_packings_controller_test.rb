require "test_helper"

class ProductPackingsControllerTest < ActionController::TestCase
  include Devise::Test::ControllerHelpers

  setup do
    @request.host = "globalsynergy-co.org"
    @request.env["HTTPS"] = "on"
    packing = Packing.new(name: "Sample Container", slug: "sample-container")
    @controller.define_singleton_method(:set_packing) { @packing = packing }
    @controller.define_singleton_method(:verify_product_packing!) do
      @product = Product.new(name: "Sample Product", slug: params[:product_id])
    end
  end

  %w[sample-a sample-b].each do |slug|
    test "shared packing uses its public Open Graph URL under #{slug}" do
      get :show, params: { product_id: slug, id: "sample-container", utm_source: "test" }
      assert_response :success
      assert_equal "/products/#{slug}/packings/sample-container", @request.path
      canonical = "https://globalsynergy-co.org/packings/sample-container"
      assert_equal [ canonical ], css_select('link[rel="canonical"]').map { |tag| tag["href"] }
      assert_equal [ canonical ], css_select('meta[property="og:url"]').map { |tag| tag["content"] }
      assert_select 'meta[property="og:title"][content="Sample Container | Global Synergy"]', count: 1
      assert_select 'meta[property="og:description"]', count: 1
      schemas = css_select('script[type="application/ld+json"]').map { |tag| JSON.parse(tag.text) }
      trail = schemas.find { |data| data["@type"] == "BreadcrumbList" }.fetch("itemListElement")
      assert_equal "https://globalsynergy-co.org/products/#{slug}", trail[-2].fetch("item")
    end
  end
end
