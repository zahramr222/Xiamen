require "test_helper"

class GradeSpecificationComparisonTest < ActionView::TestCase
  [
    %w[oxidized-bitumen oxidized-bitumen-95-25 oxidized-bitumen-85-25],
    %w[semi-refined-paraffin-wax standard-paraffin-wax unbleached-paraffin-wax],
    %w[cutback-bitumen cutback-bitumen-rapid-curing cutback-bitumen-medium-curing]
  ].each do |family, first, second|
    [ [ first, second ], [ second, first ] ].each do |source, target|
      test "#{source} links directly to the #{target} specifications" do
        show_specs(family, source, target)
        assert_select "#specification a", count: 1
        assert_select "#specification a[href='/products/#{family}/#{target}#specification']",
          text: "Compare specifications with #{target.titleize}"
        assert_select "#specification table", count: 1
      end
    end
  end

  test "the oil content page stays outside the wax comparison" do
    show_specs("semi-refined-paraffin-wax", "1-to-3-oil-content", "standard-paraffin-wax")
    assert_select "#specification a", count: 0
  end

  test "another family cannot produce a link for a reused slug" do
    show_specs("other", "oxidized-bitumen-95-25", "oxidized-bitumen-85-25")
    assert_select "#specification a", count: 0
  end

  test "missing grades do not produce guessed destinations" do
    show_specs("cutback-bitumen", "cutback-bitumen-medium-curing", "other")
    assert_select "#specification a", count: 0
  end

  test "an empty specification at the destination leaves the link out" do
    show_specs("oxidized-bitumen", "oxidized-bitumen-85-25", "oxidized-bitumen-95-25", target_data: " ")
    assert_select "#specification a", count: 0
  end

  test "the comparison needs data for both grades" do
    show_specs("cutback-bitumen", "cutback-bitumen-rapid-curing", "cutback-bitumen-medium-curing", source_data: nil)
    assert_select "#specification a", count: 0
  end

  private

  TABLE = "<table><tr><td>Sample property</td><td>Value</td></tr></table>"

  def show_specs(family, source_slug, target_slug, source_data: TABLE, target_data: TABLE)
    product = Product.new(name: family.titleize, slug: family)
    grade = Grade.new(name: source_slug.titleize, slug: source_slug, product: product)
    target = Grade.new(name: target_slug.titleize, slug: target_slug, product: product)
    grade.specifications.build(content: source_data)
    target.specifications.build(content: target_data)
    product.grades.define_singleton_method(:find_by) { |slug:| target if target.slug == slug }
    render partial: "shared/grade_specifications", locals: { grade: grade }
  end
end
