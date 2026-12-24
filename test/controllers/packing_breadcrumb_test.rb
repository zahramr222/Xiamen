require "test_helper"

class PackingBreadcrumbTest < ActionController::TestCase
  tests ProductPackingsController
  include Devise::Test::ControllerHelpers

  test "a product-specific trail ends at the shared packing canonical" do
    @request.host = "globalsynergy-co.org"
    @request.env["HTTPS"] = "on"
    product = Product.new(name: "Sample Wax", slug: "sample-wax")
    packing = Packing.new(name: "Wax Carton", slug: "wax-carton")
    @controller.define_singleton_method(:verify_product_packing!) { @product = product }
    @controller.define_singleton_method(:set_packing) { @packing = packing }

    get :show, params: { product_id: product.slug, id: packing.slug, utm_source: "sample" }

    assert_response :success
    assert_equal product_packing_path(product, packing), @request.path
    canonical = css_select('link[rel="canonical"]').sole["href"]
    assert_equal packing_url(packing), canonical
    schemas = css_select('script[type="application/ld+json"]').map { |node| JSON.parse(node.text) }
    items = schemas.find { |schema| schema["@type"] == "BreadcrumbList" }.fetch("itemListElement")
    assert_equal [ root_url, products_url, product_url(product), canonical ], items.pluck("item")
    assert_equal [ "Home", "Products", product.name, packing.name ], items.pluck("name")
  end
end
