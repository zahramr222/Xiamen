require "test_helper"

class ArticleGradeReferencesTest < ActionView::TestCase
  WAX = "paraffin-wax-industrial-applications"
  OIL_GRADE = "/products/semi-refined-paraffin-wax/1-to-3-oil-content"
  OXIDIZED = "/products/oxidized-bitumen/oxidized-bitumen-95-25"

  test "wax applications links directly to the oil content grade and keeps the article body" do
    render_guide(WAX)
    assert_select "#content a[href=?]", OIL_GRADE, text: "Paraffin Wax 1-3% Oil Content", count: 1
    assert_select "#content p", text: "Existing article."
  end

  %w[bitumen-waterproofing-membranes-coatings bitumen-procurement-specifications-supply-risks].each do |slug|
    test "#{slug} links to the existing 95/25 grade" do
      render_guide(slug)
      assert_select "#content a[href=?]", OXIDIZED, text: "Oxidized Bitumen Grade 95/25", count: 1
    end
  end

  test "a link already in the article is not repeated" do
    render_guide(WAX, content: %(<a href="#{OIL_GRADE}#specification">View data</a>))
    assert_select "#content a", count: 1, text: "View data"
    assert_select "#content a[href=?]", OIL_GRADE, count: 0
  end

  test "a grade moved to another family is not linked" do
    render_guide(WAX, wax_parent: "slack-wax")
    assert_select "#content a", count: 0
  end

  test "an unavailable grade is omitted" do
    render_guide(WAX, wax_slug: "retired")
    assert_select "#content a", count: 0
  end

  test "unrelated articles are left alone" do
    render_guide("another-guide")
    assert_select "#content a", count: 0
  end

  test "a missing body does not generate an isolated grade link" do
    render_guide(WAX, content: nil)
    assert_select "#content a", count: 0
  end

  private

  def render_guide(slug, content: "Existing article.", wax_parent: "semi-refined-paraffin-wax", wax_slug: "1-to-3-oil-content")
    @post = Post.new(slug: slug, title: "Sample guide", content: content, created_at: Time.utc(2026, 1, 1))
    @post.define_singleton_method(:published_at) { nil }

    # Use synthetic rows so the lookup and route helpers run without writing fixtures.
    products = Product.from(<<~SQL.squish)
      (VALUES (-1, 'Wax', #{Product.connection.quote(wax_parent)}),
              (-2, 'Oxidized Bitumen', 'oxidized-bitumen')) AS products(id, name, slug)
    SQL
    grades = Grade.from(<<~SQL.squish)
      (VALUES (-11, -1, 'Paraffin Wax 1-3% Oil Content', #{Grade.connection.quote(wax_slug)}),
              (-12, -2, 'Oxidized Bitumen Grade 95/25', 'oxidized-bitumen-95-25'))
      AS grades(id, product_id, name, slug)
    SQL
    products.scoping { grades.scoping { render template: "posts/show" } }
  end
end
