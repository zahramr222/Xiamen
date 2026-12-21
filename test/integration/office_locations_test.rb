require "test_helper"

class OfficeLocationsTest < ActionDispatch::IntegrationTest
  test "homepage and shared footer show only current offices" do
    host! "globalsynergy-co.org"
    https!

    get "/"
    assert_response :success
    assert_equal [ "Hong Kong", "Dubai" ], css_select(".locations-list .location-card h4").map(&:text)
    assert_equal [ "01", "02" ], css_select(".locations-list .location-number").map(&:text)
    assert_select '.global-dotted-map img[src="/images/map/map.webp?v=2"]', count: 1

    %w[/ /contact /about].each do |path|
      get path
      assert_response :success
      assert_equal [ "Hong Kong", "Dubai" ], css_select(".footer-offices .office strong").map(&:text)
    end
  end
end
