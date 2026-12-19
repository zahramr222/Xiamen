require "test_helper"

class ProductGuidesTest < ActionView::TestCase
  include ApplicationHelper

  GUIDES = {
    "penetration-bitumen" => "penetration-grade-bitumen-properties-grades-selection",
    "emulsion-bitumen" => "crs-1-vs-crs-2-differences-applications-selection",
    "cutback-bitumen" => "mc-30-mc-250-mc-3000-cutback-bitumen-guide",
    "oxidized-bitumen" => "bitumen-waterproofing-membranes-coatings",
    "semi-refined-paraffin-wax" => "paraffin-wax-industrial-applications"
  }.freeze

  test "untagged product sidebars point to their own guides, skipping missing records" do
    GUIDES.each do |product, guide|
      with_guides([ "unrelated", guide ]) do
        assert_equal [ "/posts/#{guide}" ], links_for(product)
      end
    end
  end

  test "removed guides do not result in random articles or broken links" do
    with_guides([ "unrelated" ]) do
      assert_empty links_for("oxidized-bitumen")
    end
  end

  test "editorial order and the caller's limit govern the links" do
    first = GUIDES.fetch("penetration-bitumen")
    second = "penetration-bitumen-20-30-70-100-160-220-guide"
    with_guides([ second, first ]) do
      assert_equal [ "/posts/#{first}", "/posts/#{second}" ], links_for("penetration-bitumen")
      assert_equal [ "/posts/#{first}" ], links_for("penetration-bitumen", limit: 1)
    end
  end

  test "explicit lists and tag matches still win" do
    with_guides(GUIDES.values) do
      chosen = Post.find_by!(slug: GUIDES.fetch("emulsion-bitumen"))
      expected = [ "/posts/#{chosen.slug}" ]
      assert_equal expected, links_for("cutback-bitumen", posts: [ chosen ])
      assert_empty links_for("cutback-bitumen", posts: [])
      define_singleton_method(:find_related_posts) { |_, _| [ chosen ] }
      assert_equal expected, links_for("cutback-bitumen")
    end
  end

  private

  def links_for(slug, **options)
    html = related_articles(Product.new(slug: slug), **options)
    Nokogiri::HTML5.fragment(html.to_s).css("a.grade-related-link").map { |a| a["href"] }
  end

  # A read-only set of posts exercises the real ordering and URL helpers without fixtures.
  def with_guides(slugs, &block)
    rows = slugs.each_with_index.map do |slug, index|
      "(-#{index + 1}, #{Post.connection.quote(slug)}, 'Guide', 'Articles', 'Summary')"
    end
    Post.from("(VALUES #{rows.join(', ')}) AS posts(id, slug, title, post_type, summery)").scoping(&block)
  end
end
