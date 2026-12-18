require "test_helper"

class ImageLayoutTest < ActionDispatch::IntegrationTest
  test "both brand images reserve their aspect ratio across public layouts" do
    [ root_path, contact_path ].each do |path|
      get path
      assert_response :success
      header = css_select("img.header-brand-image").sole
      footer = css_select("img.footer-brand-image").sole
      assert_equal header["src"], footer["src"]
      assert_not_equal "lazy", header["loading"]
      [ header, footer ].each do |logo|
        assert_equal "Global Synergy", logo["alt"]
        assert_equal %w[2168 725], [ logo["width"], logo["height"] ]
      end
    end
  end

  test "homepage reserves space for the company image and defers the lower map" do
    get root_path
    assert_response :success
    about = css_select(".about-image img").sole
    assert_equal %w[1376 768], [ about["width"], about["height"] ]
    assert_not_equal "lazy", about["loading"]
    map = css_select('img.map-image[src="/images/map/map.webp"]').sole
    assert_equal %w[1564 911], [ map["width"], map["height"] ]
    assert_equal "lazy", map["loading"]
  end
end
