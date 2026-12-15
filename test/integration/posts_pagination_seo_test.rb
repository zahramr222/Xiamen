require "test_helper"

class PostsPaginationSeoTest < ActionDispatch::IntegrationTest
  setup do
    host! "globalsynergy-co.org"
    https!
  end

  test "first page drops tracking parameters and unsupported categories" do
    check_archive({ page: "1", type: "other", utm_source: "test" }, "/posts")
    check_archive({ type: "Reports", page: "1" }, "/posts?type=reports")
  end

  test "subsequent archive pages have distinct canonical and Open Graph URLs" do
    check_archive({ page: "2", utm_source: "test" }, "/posts?page=2")
    check_archive({ page: "3" }, "/posts?page=3")
    check_archive({ type: "articles", page: "2", ref: "test" }, "/posts?page=2&type=articles")
  end

  private

  def check_archive(params, path)
    get posts_path, params: params
    assert_response :success
    expected = "https://globalsynergy-co.org#{path}"
    assert_equal [ expected ], css_select('link[rel="canonical"]').map { |node| node["href"] }
    assert_equal [ expected ], css_select('meta[property="og:url"]').map { |node| node["content"] }
  end
end
