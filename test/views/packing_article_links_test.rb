require "test_helper"

class PackingArticleLinksTest < ActionView::TestCase
  PROCUREMENT = "bitumen-procurement-specifications-supply-risks"
  GRADES = "penetration-grade-bitumen-properties-grades-selection"
  ROADS = "bitumen-road-construction-applications"

  %w[bitutainer jumbo-bags new-steel-drums].each do |slug|
    test "#{slug} prioritizes procurement and grade selection without unrelated links" do
      with_posts(ROADS => "Applications", "old-market-report" => "Reports",
        GRADES => "Articles", PROCUREMENT => "Reports") do
        assert_equal [ PROCUREMENT, GRADES, ROADS ].map { |id| "/posts/#{id}" }, links_for(slug)
      end
    end
  end

  test "a tag match still takes priority over the guides" do
    with_posts(PROCUREMENT => "Reports", "chosen" => "Articles") do
      view.define_singleton_method(:find_related_posts) { |_, _| Post.where(slug: "chosen") }
      assert_equal [ "/posts/chosen" ], links_for("bitutainer")
    end
  end

  test "missing and reclassified guides leave just the available article" do
    with_posts("unrelated" => "Reports", GRADES => "Articles", ROADS => "News") do
      assert_equal [ "/posts/#{GRADES}" ], links_for("jumbo-bags")
    end
  end

  test "no matching guides leaves no empty heading or random links" do
    with_posts("unrelated" => "Articles") do
      assert_empty links_for("new-steel-drums")
      assert_empty view.content_for(:right_sidebar).to_s.strip
    end
  end

  test "other packing pages retain their existing fallback" do
    with_posts("wax-guide" => "Articles") do
      assert_equal [ "/posts/wax-guide" ], links_for("paraffin-wax-carton")
    end
  end

  test "a product-specific packing keeps the existing fallback" do
    @product = Product.new(slug: "slack-wax")
    with_posts("wax-guide" => "Articles") do
      assert_equal [ "/posts/wax-guide" ], links_for("new-steel-drums")
    end
  end

  private

  def links_for(slug)
    @packing = Packing.new(slug: slug, name: slug.titleize)
    render template: "packings/show"
    sidebar = Nokogiri::HTML5.fragment(view.content_for(:right_sidebar).to_s)
    sidebar.css("a.grade-related-link").map { |link| link["href"] }
  end

  # Only the supplied synthetic posts can appear in the sidebar.
  def with_posts(posts, &block)
    rows = posts.each_with_index.map do |(slug, kind), index|
      values = [ -index - 1, slug, "Guide", kind, "Summary" ].map { |value| Post.connection.quote(value) }
      "(#{values.join(", ")})"
    end
    Post.from("(VALUES #{rows.join(', ')}) AS posts(id, slug, title, post_type, summery)").scoping(&block)
  end
end
