require "test_helper"

class PackingCardLinksTest < ActionView::TestCase
  setup do
    @packings = [
      Packing.new(id: -1, name: "Bitutainer", slug: "bitutainer"),
      Packing.new(id: -2, name: "New Steel Drums", slug: "new-steel-drums")
    ]
  end

  test "the catalogue distinguishes links to the shared packing pages" do
    @pagy = Struct.new(:pages).new(1)
    view.define_singleton_method(:user_signed_in?) { false }
    render template: "packings/index"
    assert_named_links "/packings"
  end

  test "the product retains its scoped links with individual labels" do
    @product = Product.new(name: "Oxidized Bitumen", slug: "oxidized-bitumen")
    @grades = []
    render template: "products/show"
    assert_named_links "/products/oxidized-bitumen/packings"
  end

  test "grade cards use shared packing URLs and escape names" do
    @grade = Grade.new(name: "Example", slug: "example")
    @packings.last.name = "Steel & <em>lined</em> drums"
    @packings.define_singleton_method(:exists?) { any? }
    choices = @packings
    @grade.define_singleton_method(:packings) { choices }
    render template: "grades/show"
    assert_named_links "/packings"
    assert_select "a.product-packing-link em", count: 0
  end

  test "fallback grade cards handle a missing name or destination" do
    @grade = Grade.new(name: "Sample wax", slug: "sample-wax")
    @grade.define_singleton_method(:packing_options) do
      [ { id: "carton", name: "Wax Carton" }, { id: "bulk", name: " " }, { name: "Unlinked" } ]
    end
    render template: "grades/show"
    assert_select "a.product-packing-link", count: 2
    assert_select "a[href='/packings/carton']", text: "View Wax Carton details"
    assert_select "a[href='/packings/bulk']", text: "View packing details"
  end

  private

  def assert_named_links(prefix)
    assert_select "a.product-packing-link", count: @packings.size
    @packings.each do |packing|
      assert_select "a.product-packing-link[href='#{prefix}/#{packing.slug}']", text: "View #{packing.name} details", count: 1
    end
  end
end
