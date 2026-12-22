require "test_helper"

class GradeArticleLinksTest < ActionView::TestCase
  CRS = "crs-1-vs-crs-2-differences-applications-selection"
  ROADS = "bitumen-road-construction-applications"
  ROOFING = "bitumen-roofing-systems-installation-maintenance"
  WATERPROOFING = "bitumen-waterproofing-membranes-coatings"
  WAX = "paraffin-wax-industrial-applications"

  %w[bitumen-emulsion-crs-1 bitumen-emulsion-crs-2].each do |slug|
    test "#{slug} leads back to the comparison and road application guides" do
      with_articles([ ROADS, "unrelated", CRS ]) do
        assert_equal [ "/posts/#{CRS}", "/posts/#{ROADS}" ], links_for("emulsion-bitumen", slug)
      end
    end
  end

  test "95/25 links to relevant applications in a stable order" do
    with_articles([ ROOFING, "unrelated", WATERPROOFING ]) do
      assert_equal [ "/posts/#{WATERPROOFING}", "/posts/#{ROOFING}" ],
        links_for("oxidized-bitumen", "oxidized-bitumen-95-25")
    end
  end

  test "wax grades skip unrelated articles" do
    with_articles([ "unrelated", WAX ]) do
      assert_equal [ "/posts/#{WAX}" ], links_for("semi-refined-paraffin-wax", "1-to-3-oil-content")
    end
  end

  test "a missing first guide still leaves the second guide accessible" do
    with_articles([ ROOFING, "unrelated" ]) do
      assert_equal [ "/posts/#{ROOFING}" ], links_for("oxidized-bitumen", "oxidized-bitumen-85-25")
    end
  end

  test "missing or reclassified guides cannot create dead links or unrelated suggestions" do
    with_articles([ "unrelated" ], reports: [ ROOFING ]) do
      assert_empty links_for("oxidized-bitumen", "oxidized-bitumen-95-25")
    end
  end

  test "another emulsion grade retains the existing fallback" do
    with_articles([ "other-article" ]) do
      assert_equal [ "/posts/other-article" ], links_for("emulsion-bitumen", "bitumen-emulsion-css-1")
    end
  end

  test "tag matches take priority over the default guides" do
    with_articles([ "editorial-choice", WAX ]) do
      view.define_singleton_method(:find_related_posts) { |_, _| Post.where(slug: "editorial-choice") }
      assert_equal [ "/posts/editorial-choice" ], links_for("semi-refined-paraffin-wax", "unbleached-paraffin-wax")
    end
  end

  private

  def links_for(product, slug)
    @grade = Grade.new(name: "Sample grade", slug: slug, product: Product.new(slug: product))
    render template: "grades/show"
    sidebar = Nokogiri::HTML5.fragment(view.content_for(:right_sidebar).to_s)
    sidebar.css("a.grade-related-link").map { |link| link["href"] }
  end

  # Exercise article filtering and ordering with read-only synthetic rows.
  def with_articles(slugs, reports: [], &block)
    rows = (slugs + reports).each_with_index.map do |slug, index|
      kind = reports.include?(slug) ? "Reports" : "Applications"
      "(-#{index + 1}, #{Post.connection.quote(slug)}, 'Guide', '#{kind}', 'Summary')"
    end
    Post.from("(VALUES #{rows.join(', ')}) AS posts(id, slug, title, post_type, summery)").scoping(&block)
  end
end
