require "test_helper"

class LegacyDestinationTest < ActionDispatch::IntegrationTest
  setup do
    host! "globalsynergy-co.org"
    https!
  end

  {
    "/posts/quick-brief-to-rpo-types" => "/posts/rubber-process-oil-rpo-types-applications",
    "/posts/saudi-arabia-is-cooking-up-a-surprise-for-the-oil-markets" => "/posts/saudi-production-cuts-oil-markets-2023-archive",
    "/posts/applications" => "/posts?type=applications",
    "/grades/mc-70" => "/products/cutback-bitumen/cutback-bitumen-medium-curing",
    "/grades/rc-250" => "/products/cutback-bitumen/cutback-bitumen-rapid-curing"
  }.each do |legacy, destination|
    test "#{legacy} permanently redirects straight to #{destination}" do
      get legacy
      assert_response :moved_permanently
      assert_equal "https://globalsynergy-co.org#{destination}", response.location
    end
  end

  test "the old applications path keeps the category even with tracking parameters" do
    get "/posts/applications", params: { utm_source: "test", type: "news" }
    assert_response :moved_permanently
    assert_equal "https://globalsynergy-co.org/posts?type=applications", response.location
    follow_redirect!
    assert_response :success
    assert_select "title", /Applications/
  end
end
