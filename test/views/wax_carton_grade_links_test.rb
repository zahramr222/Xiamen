require "test_helper"

class WaxCartonGradeLinksTest < ActionView::TestCase
  setup do
    @wax = Product.new(id: -1, slug: "semi-refined-paraffin-wax", name: "Semi-Refined Paraffin Wax")
    @standard = Grade.new(id: -1, product: @wax, slug: "standard-paraffin-wax", name: "Standard Paraffin Wax")
    @unbleached = Grade.new(id: -2, product: @wax, slug: "unbleached-paraffin-wax", name: "Unbleached Paraffin Wax")
    @low_oil = Grade.new(id: -3, product: @wax, slug: "1-to-3-oil-content", name: "Paraffin Wax 1-3% Oil Content")
  end

  test "the carton links to each grade table outside the existing family card" do
    show_packing([ @standard, @unbleached, @low_oil ])
    assert_select "#products .product-grade-card[href='/products/semi-refined-paraffin-wax']", count: 1
    assert_select "#products .packing-grade-specifications a", count: 3
    @grades.each do |grade|
      assert_select "#products a[href='/products/semi-refined-paraffin-wax/#{grade.slug}#specification']", text: grade.name
    end
  end

  test "the product-scoped carton keeps only associated grades with data" do
    @product = @wax
    show_packing([ @standard, @standard, @unbleached ], data: [ [ -1, "A" ], [ -1, "B" ], [ -2, "  " ], [ -3, "C" ] ])
    assert_select "#products .packing-grade-specifications a", count: 1, text: @standard.name
  end

  test "missing data leaves no heading or empty links" do
    show_packing([ @standard, @unbleached ], data: [ [ -1, nil ] ])
    assert_select ".packing-grade-specifications", count: 0
  end

  test "other packings keep their existing navigation" do
    show_packing([ @standard ], slug: "bulk")
    assert_select ".packing-grade-specifications", count: 0
    assert_select "#products .product-grade-card", count: 1
  end

  test "unrelated, unnamed and redirected grades do not become links" do
    @standard.product = Product.new(id: -2, name: "Other", slug: "other")
    @unbleached.name = " "
    @low_oil.name = @wax.name
    single = @low_oil
    @wax.define_singleton_method(:single_named_grade) { single }
    show_packing([ @standard, @unbleached, @low_oil ])
    assert_select ".packing-grade-specifications", count: 0
  end

  private

  def show_packing(grades, slug: "paraffin-wax-carton", data: nil)
    @packing = Packing.new(name: slug.titleize, slug: slug)
    @grades = grades
    @products = grades.map(&:product).uniq
    view.define_singleton_method(:related_articles) { |*, **| nil }
    data ||= grades.map { |grade| [ grade.id, "Specification" ] }
    rows = data.map { |id, content| "(#{Integer(id)}, #{Specification.connection.quote(content)})" }
    Specification.from("(VALUES #{rows.join(', ')}) AS specifications(grade_id, content)").scoping do
      render template: "packings/show"
    end
  end
end
