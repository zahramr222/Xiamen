require "test_helper"

class IndustrialProductLinksTest < ActionView::TestCase
  include GradeLinksHelper

  setup do
    view.define_singleton_method(:user_signed_in?) { false }
  end

  test "the catalogue links directly to three current industrial grades and their parent" do
    @other_products = Product.new(name: "Other Products", slug: "other-products")
    @other_products.grades.build(name: "Grease", slug: "grease")
    @other_products.grades.build(name: "Sulphur", slug: "sulphur")
    @other_products.grades.build(name: "Caustic Soda", slug: "caustic-soda")

    assert_equal [
      [ "Sulphur", "/products/other-products/sulphur" ],
      [ "Caustic Soda", "/products/other-products/caustic-soda" ],
      [ "Grease", "/products/other-products/grease" ],
      [ "Learn More", "/products/other-products" ]
    ], industrial_links
  end

  test "missing grades and unselected entries do not generate links" do
    @other_products = Product.new(name: "Other Products", slug: "other-products")
    @other_products.grades.build(name: "Grease & Oils", slug: "grease")
    @other_products.grades.build(name: "Extra", slug: "extra")

    assert_equal [
      [ "Grease & Oils", "/products/other-products/grease" ],
      [ "Learn More", "/products/other-products" ]
    ], industrial_links
  end

  test "a missing product group leaves no link back to the catalogue itself" do
    @other_products = nil
    assert_empty industrial_links
  end

  test "the group remains reachable when there are no grades to feature" do
    @other_products = Product.new(name: "Other Products", slug: "other-products")
    assert_equal [ [ "Learn More", "/products/other-products" ] ], industrial_links
  end

  private

  def industrial_links
    html = render(template: "products/index")
    card = Nokogiri::HTML5.fragment(html).css(".other-product-card").find do |node|
      node.at_css("h3").text.strip == "Other Products"
    end
    card.css("a").map { |a| [ a.text.squish, a["href"] ] }
  end
end
