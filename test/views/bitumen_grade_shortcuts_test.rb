require "test_helper"

class BitumenGradeShortcutsTest < ActionView::TestCase
  GRADES = [
    [ -1, "oxidized-bitumen-95-25", "Oxidized 95/25" ],
    [ -1, "oxidized-bitumen-85-25", "Oxidized 85/25" ],
    [ -2, "bitumen-penetration-60-70", "Penetration 60/70" ],
    [ -3, "cutback-bitumen-rapid-curing", "Cutback RC" ],
    [ -3, "cutback-bitumen-medium-curing", "Cutback MC" ],
    [ -4, "bitumen-emulsion-crs-1", "Emulsion CRS-1" ],
    [ -4, "bitumen-emulsion-crs-2", "Emulsion CRS-2" ]
  ].freeze

  setup do
    @oxidized_bitumen = family(-1, "oxidized")
    @penetration_bitumen = family(-2, "penetration")
    @cutback_bitumen = family(-3, "cutback")
    @emulsion_bitumen = family(-4, "emulsion")
  end

  test "the sales page links to seven nested grade tables and keeps all family links" do
    show_grades(GRADES.reverse)
    assert_select ".bitumen-product-link", count: 4
    assert_equal GRADES.map(&:last), css_select(".bitumen-products a[href$='#specification']").map(&:text)
    families = [ @oxidized_bitumen, @penetration_bitumen, @cutback_bitumen, @emulsion_bitumen ].index_by(&:id)
    GRADES.each do |id, slug, label|
      path = "/products/#{families.fetch(id).slug}/#{slug}#specification"
      assert_select ".bitumen-products a[href='#{path}']", text: label, count: 1
    end
    assert_select ".bitumen-hero-actions a[href='/inquiry']", count: 1
  end

  test "an absent product and a misplaced grade do not create guessed links" do
    @penetration_bitumen = nil
    show_grades([ [ -3, "oxidized-bitumen-95-25", "Wrong family" ], GRADES[2], GRADES.last ])
    assert_equal [ "Emulsion CRS-2" ], css_select(".bitumen-products a[href$='#specification']").map(&:text)
    assert_select ".bitumen-product-link[href='/products']", count: 1
  end

  test "only grades with nonblank specifications appear once" do
    show_grades(GRADES.first(4), data: [ [ -1, "  " ], [ -4, "Table A" ], [ -4, "Table B" ] ])
    assert_equal [ "Cutback RC" ], css_select(".bitumen-products a[href$='#specification']").map(&:text)
  end

  test "no usable specifications leave no empty heading" do
    show_grades(GRADES.first(1), data: [ [ -1, nil ] ])
    assert_select ".bitumen-grade-specifications", count: 0
    assert_select ".bitumen-product-link", count: 4
  end

  test "a single grade named after the family does not link through a redirect" do
    show_grades([ [ -1, "oxidized-bitumen-95-25", " oxidized BITUMEN " ] ])
    assert_select ".bitumen-grade-specifications", count: 0
    assert_select ".bitumen-product-link[href='/products/oxidized-bitumen']", count: 1
  end

  test "a matching display name is still a grade URL when the family has siblings" do
    show_grades([ [ -1, "oxidized-bitumen-95-25", "Oxidized Bitumen" ], GRADES[1] ])
    assert_equal [ "Oxidized 95/25", "Oxidized 85/25" ], css_select(".bitumen-grade-specifications a").map(&:text)
  end

  private

  def family(id, type)
    product = Product.new(id: id, slug: "#{type}-bitumen", name: "#{type.capitalize} Bitumen")
    # A new record's association is empty. Use the same synthetic rows for the canonical check.
    product.define_singleton_method(:grades) { Grade.where(product_id: id) }
    product
  end

  # Exercise the real page and associations without persisting records.
  def show_grades(grades, data: nil)
    rows = grades.each_with_index.map { |grade, i| [ -i - 1, *grade ] }
    data ||= rows.map { |id, *| [ id, "Specifications" ] }
    specs = data.each_with_index.map { |pair, i| [ -i - 1, *pair ] }
    Grade.from("(VALUES #{values(rows)}) AS grades(id, product_id, slug, name)").scoping do
      Specification.from("(VALUES #{values(specs)}) AS specifications(id, grade_id, content)").scoping do
        render template: "products/bitumen"
      end
    end
  end

  def values(rows)
    rows.map { |row| "(#{row.map { |value| Grade.connection.quote(value) }.join(', ')})" }.join(", ")
  end
end
