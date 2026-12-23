require "test_helper"

class GradeFamilyNavigationTest < ActionController::TestCase
  tests GradesController
  include Devise::Test::ControllerHelpers

  setup do
    @request.host = "globalsynergy-co.org"
    @request.env["HTTPS"] = "on"
  end

  [
    [ "Emulsion Bitumen", "bitumen-emulsion-crs-1" ],
    [ "Emulsion Bitumen", "bitumen-emulsion-crs-2" ],
    [ "Oxidized Bitumen", "oxidized-bitumen-95-25" ],
    [ "Semi Refined Paraffin Wax", "1-to-3-oil-content" ]
  ].each do |name, slug|
    test "#{slug} links to its grade list and names the same family in the trail" do
      product = Product.new(id: -1, name: name, slug: name.parameterize)
      grade = Grade.new(id: -2, name: "Example grade", slug: slug, product: product)
      @controller.define_singleton_method(:set_grade) { @grade = grade }

      # Supply the product lookup with a read-only row, without persisting fixtures.
      row = [ product.id, product.name, product.slug ].map { |value| Product.connection.quote(value) }
      Product.from("(VALUES (#{row.join(', ')})) AS products(id, name, slug)").scoping do
        get :show, params: { product_id: product.slug, id: slug, utm_source: "example" }
      end

      assert_response :success
      url = product_grade_url(product, grade)
      assert_select "link[rel='canonical'][href='#{url}']", count: 1
      assert_equal [ root_url, products_url, product_url(product), url ], trail.pluck("item")
      assert_equal [ "Home", "Products", name, grade.name ], trail.pluck("name")
      assert_equal [ 1, 2, 3, 4 ], trail.pluck("position")
      target = product_path(product, anchor: "grades")
      assert_select "main a[href='#{target}']", text: "View all #{name} grades", count: 1
    end
  end

  test "an unassigned grade keeps its public path and skips the private grade index" do
    grade = Grade.new(id: -2, name: "Other", slug: "other")
    @controller.define_singleton_method(:set_grade) { @grade = grade }
    get :show, params: { id: grade.slug }
    assert_response :success
    assert_equal [ root_url, products_url, grade_url(grade) ], trail.pluck("item")
    assert_select "main a[href$='#grades']", count: 0
  end

  private

  def trail
    schemas = css_select('script[type="application/ld+json"]').map { |node| JSON.parse(node.text) }
    schemas.select { |schema| schema["@type"] == "BreadcrumbList" }.sole.fetch("itemListElement")
  end
end
