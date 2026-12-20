require "test_helper"

class HomepageMetadataTest < ActionDispatch::IntegrationTest
  setup do
    host! "globalsynergy-co.org"
    https!
    get root_path, params: { utm_source: "test" }
    assert_response :success
  end

  test "the homepage and both share cards use the commercial title and a clean URL" do
    title = "Bitumen Supplier & Exporter | Global Synergy"
    assert_select "title", text: title, count: 1
    assert_select 'link[rel="canonical"][href="https://globalsynergy-co.org/"]', count: 1
    assert_meta "og:url", "https://globalsynergy-co.org/"
    assert_meta "og:title", title
    assert_meta "twitter:title", title
  end

  test "one buyer description covers grades, packing and a quote" do
    assert_select 'meta[name="description"]', count: 1
    description = css_select('meta[name="description"]').first["content"]
    assert_operator description.length, :<=, 160
    assert_match(/grades/i, description)
    assert_match(/packing/i, description)
    assert_match(/quote/i, description)
    assert_meta "og:description", description
    assert_meta "twitter:description", description
  end

  test "share cards reference the existing public bitumen photo with alternative text" do
    assert Rails.public_path.join("images/bitumen.webp").file?
    assert_meta "twitter:card", "summary_large_image"
    %w[og twitter].each do |prefix|
      assert_meta "#{prefix}:image", "https://globalsynergy-co.org/images/bitumen.webp"
      assert_meta "#{prefix}:image:alt", "Rows of black drums beside bitumen storage tanks"
    end
  end

  private

  def assert_meta(key, value)
    attribute = key.start_with?("og:") ? "property" : "name"
    assert_equal [ value ], css_select(%(meta[#{attribute}="#{key}"])).map { |tag| tag["content"] }, key
  end
end
