require "test_helper"

class ProductSupplyFactsTest < ActionView::TestCase
  setup do
    @product = Product.new(name: "Sample Wax", slug: "sample-wax")
    @grades = []
    @packings = []
  end

  test "a missing capacity shows the number of listed packings and links to them" do
    @packings = %w[carton bag].map.with_index do |name, index|
      Packing.new(id: -index - 1, name: name, slug: name)
    end
    render template: "products/show"

    assert_select ".product-stats", count: 1
    assert_select ".product-stats .product-stat-label", text: "MT / Month Supply", count: 0
    assert_select ".product-stats a[href='#packings'] .product-stat-number", text: "2"
    assert_select ".product-stats a[href='#packings'] .product-stat-label", text: "Packing Options"
    assert_select "#packings .product-packing-card", count: 2
  end

  test "a single carton links to the existing packing section in the singular" do
    @packings = [ Packing.new(id: -1, name: "Carton", slug: "carton") ]
    render template: "products/show"

    assert_select ".product-stats a[href='#packings'] .product-stat-label", text: "Packing Option"
    assert_select "#packings .product-packing-card", count: 1
  end

  test "without a capacity or packing options the buyer can ask about supply" do
    @product.define_singleton_method(:supply_capacity) { " " }
    render template: "products/show"

    assert_select ".product-stats a[href='/inquiry']", text: /Supply Capacity/
    assert_select ".product-stats a[href='#packings']", count: 0
    assert_select ".supply-badge", count: 0
  end

  test "a supplied value keeps its units and existing badge" do
    @product.define_singleton_method(:supply_capacity) { 125 }
    render template: "products/show"

    assert_select ".product-stats .product-stat-number", text: "125"
    assert_select ".product-stats .product-stat-label", text: "MT / Month Supply"
    assert_select ".supply-badge", text: "Supply Capacity: 125 MT / Month"
  end

  test "the single named grade layout still omits the statistics" do
    @single_named_grade = Grade.new(name: @product.name, slug: @product.slug)
    render template: "products/show"

    assert_select ".product-stats", count: 0
  end
end
