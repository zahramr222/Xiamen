require "test_helper"

class BitumenApplicationsTest < ActionDispatch::IntegrationTest
  setup do
    host! "globalsynergy-co.org"
    https!
  end

  test "the retired article leads directly to bitumen uses and preserves the page canonical" do
    get "/posts/bitumen-applications", params: { utm_source: "sample" }
    assert_response :moved_permanently
    assert_equal "https://globalsynergy-co.org/products/bitumen#applications", response.location
    follow_redirect!
    assert_response :success
    assert_select "#applications .bitumen-product-card", count: 4
    assert_select 'link[rel="canonical"][href="https://globalsynergy-co.org/products/bitumen"]', count: 1
    assert_select "title", /Bitumen Supplier & Exporter/
  end

  test "a restored article keeps its public URL" do
    restored = Post.from(<<~SQL.squish)
      (SELECT -10 AS id, 'bitumen-applications' AS slug, 'Bitumen Applications' AS title,
              'Sample content' AS content, 'Applications' AS post_type, '' AS summery,
              '' AS meta_title, '' AS meta_description, CURRENT_TIMESTAMP AS created_at,
              CURRENT_TIMESTAMP AS updated_at, CURRENT_TIMESTAMP AS published_at) AS posts
    SQL
    restored.scoping do
      get "/posts/bitumen-applications"
      assert_response :success
      assert_select "#content", /Sample content/
    end
  end

  test "a similar missing post and non-HTML path are not redirected" do
    get "/posts/bitumen-applications-missing"
    assert_response :not_found
    get "/posts/bitumen-applications.json"
    assert_response :not_found
  end

  test "only current bitumen application guides appear in the navigation" do
    with_application_posts do
      get "/products/bitumen"
      assert_response :success
      links = css_select("#applications nav a")
      assert_equal [ "Road construction", "Waterproofing", "Roofing" ], links.map(&:text)
      assert_equal %w[
        /posts/bitumen-road-construction-applications
        /posts/bitumen-waterproofing-membranes-coatings
        /posts/bitumen-roofing-systems-installation-maintenance
      ], links.map { |link| link["href"] }
    end
  end

  test "a reclassified guide is skipped without suppressing the remaining links" do
    with_application_posts(roofing_type: "News") do
      get "/products/bitumen"
      assert_response :success
      assert_equal [ "Road construction", "Waterproofing" ], css_select("#applications nav a").map(&:text)
    end
  end

  test "missing guides leave no empty navigation" do
    Post.none.scoping do
      get "/products/bitumen"
      assert_response :success
      assert_select "#applications", count: 1
      assert_select "#applications nav", count: 0
    end
  end

  private

  def with_application_posts(roofing_type: "Applications", &block)
    Post.from(<<~SQL.squish).scoping(&block)
      (VALUES ('bitumen-roofing-systems-installation-maintenance', #{Post.connection.quote(roofing_type)}),
              ('bitumen-road-construction-applications', 'Applications'),
              ('paraffin-wax-industrial-applications', 'Applications'),
              ('bitumen-waterproofing-membranes-coatings', 'Applications'))
      AS posts(slug, post_type)
    SQL
  end
end
