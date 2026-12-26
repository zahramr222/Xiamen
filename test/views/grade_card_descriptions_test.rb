require "test_helper"

class GradeCardDescriptionsTest < ActionView::TestCase
  test "each grade card uses its own description and keeps the existing route" do
    grades = [
      Grade.new(name: "CRS-1", slug: "bitumen-emulsion-crs-1", meta_description: "Example for tack coats."),
      Grade.new(name: "CRS-2", slug: "bitumen-emulsion-crs-2", meta_description: "Example for chip sealing.")
    ]
    render_cards("emulsion-bitumen", grades)

    assert_select "#grades a.product-grade-card", count: 2
    grades.each do |grade|
      assert_select "a[href='/products/emulsion-bitumen/#{grade.slug}']" do
        assert_select "h3", text: grade.name
        assert_select "p", text: grade.meta_description
      end
    end
  end

  test "a supplied summary takes precedence over grade metadata" do
    grade = Grade.new(name: "Wax", slug: "wax", meta_description: "Earlier description")
    grade.define_singleton_method(:summary) { "Editorial summary" }
    render_cards("semi-refined-paraffin-wax", [ grade ])

    assert_select "#grades .product-grade-content p", text: "Editorial summary"
  end

  test "a blank summary falls through and markup is reduced to plain text" do
    grade = Grade.new(name: "95/25", slug: "oxidized-bitumen-95-25",
      meta_description: "<strong>Grade</strong> &amp; use <script>bad()</script>")
    grade.define_singleton_method(:summary) { " " }
    render_cards("oxidized-bitumen", [ grade ])

    assert_select ".product-grade-content p", text: "Grade & use"
    assert_select ".product-grade-content p *", count: 0
  end

  test "a missing description leaves a useful label without a quality claim" do
    grade = Grade.new(name: "Sample grade", slug: "sample", meta_description: "  ")
    render_cards("example", [ grade ])

    assert_select ".product-grade-content p", text: "View details for Sample grade."
  end

  test "the SN500 card follows the existing buyer guide" do
    grade = Grade.new(name: "SN500", slug: "base-oil-sn-500")
    grade.meta_description = BuyerGuide.for(grade).fetch(:previous_description)
    render_cards("base-oil", [ grade ])
    assert_select ".product-grade-content p", text: BuyerGuide.for(grade).fetch(:description)
  end

  test "the SN500 card respects later catalogue edits" do
    grade = Grade.new(name: "SN500", slug: "base-oil-sn-500", meta_description: "Custom description from the catalogue.")
    render_cards("base-oil", [ grade ])
    assert_select ".product-grade-content p", text: grade.meta_description
  end

  private

  def render_cards(slug, grades)
    @product = Product.new(name: slug.titleize, slug: slug)
    @product.define_singleton_method(:grades) { grades }
    @grades = grades
    @packings = []
    view.define_singleton_method(:related_articles) { |*, **| nil }
    render template: "products/show"
  end
end
