require "test_helper"

class PostsHelperTest < ActionView::TestCase
  include ApplicationHelper
  include GradeLinksHelper

  test "article links use the same public routes as the grade menu" do
    examples = {
      "base-oil" => %w[base-oil-sn-150 base-oil-sn-500],
      "semi-refined-paraffin-wax" => %w[standard-paraffin-wax unbleached-paraffin-wax],
      "penetration-bitumen" => %w[bitumen-penetration-60-70 bitumen-penetration-80-100]
    }
    grades = examples.flat_map do |parent, slugs|
      product = Product.new(name: parent, slug: parent)
      slugs.map { |slug| Grade.new(name: slug, slug: slug, product: product) }
    end
    rpo = Product.new(name: "RPO", slug: "rpo")
    single = Grade.new(name: "RPO", slug: "rpo", product: rpo)
    rpo.define_singleton_method(:single_named_grade) { single }
    grades << single
    lookups = []
    define_singleton_method(:article_grades) do |slugs|
      lookups << slugs
      grades
    end

    anchors = grades.map { |grade| %(<a href="/grades/#{grade.slug}">#{grade.name}</a>) }
    html = post_body_html((anchors + [ anchors.first ]).join(" "))
    links = Nokogiri::HTML5.fragment(html).css("a")
    expected = examples.flat_map { |parent, slugs| slugs.map { |slug| "/products/#{parent}/#{slug}" } }
    assert_equal expected + [ "/products/rpo", expected.first ], links.map { |a| a["href"] }
    assert_equal "RPO", links[-2].text
    assert_equal [ grades.map(&:slug) ], lookups
  end

  test "unknown or external links and the sanitizer are preserved" do
    product = Product.new(name: "Base Oil", slug: "base-oil")
    grade = Grade.new(name: "SN500", slug: "base-oil-sn-500", product: product)
    define_singleton_method(:article_grades) { |_| [ grade ] }
    html = post_body_html(<<~HTML)
      <a href="/grades/unknown">Unknown</a>
      <a href="https://example.org/grades/rpo">External</a>
      <a href="/grades/rpo?ref=pdf#spec">With parameters</a>
      <a href="javascript:alert(1)" onclick="alert(1)">Unsafe</a>
      <strong>Oil &amp; wax</strong>
      <table><tr><td><a href="/grades/base-oil-sn-500">SN500</a></td><td>12 &amp; 13</td></tr></table>
    HTML
    fragment = Nokogiri::HTML5.fragment(html)
    assert_equal [ "/grades/unknown", "https://example.org/grades/rpo", "/grades/rpo?ref=pdf#spec", nil,
      "/products/base-oil/base-oil-sn-500" ],
      fragment.css("a").map { |a| a["href"] }
    assert_equal [ "SN500", "12 & 13" ], fragment.css("td").map(&:text)
    assert_empty fragment.css("[onclick]")
    assert_equal "Oil & wax", fragment.at_css("strong").text
  end

  test "a missing grade keeps the existing link" do
    define_singleton_method(:article_grades) { |_| [] }
    body = '<a href="/grades/rpo">RPO</a>'
    assert_equal safe_content_html(simple_format(body)), post_body_html(body)
  end

  test "no grade queries for plain text and unrelated links" do
    define_singleton_method(:article_grades) { |_| flunk "unexpected grade lookup" }
    body = 'See <a href="/products/rpo">RPO</a>, <a href="/grades/20-30">20/30</a> and /grades/rpo.'
    assert_equal safe_content_html(simple_format(body)), post_body_html(body)
  end
end
