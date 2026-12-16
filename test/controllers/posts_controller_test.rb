require "test_helper"

class PostsControllerTest < ActionController::TestCase
  include Devise::Test::ControllerHelpers

  test "the article heading preserves technical names and matches the structured headline" do
    title = "API Groups II & III: a buyer's guide"
    post = Post.new(title: title, slug: "sample-guide", post_type: "Articles", updated_at: Time.current)
    post.content = '<table><tr><th>Groups</th><td><a href="/products/base-oil">II &amp; III</a></td></tr></table>'
    post.define_singleton_method(:publication_date) { updated_at }
    @controller.define_singleton_method(:set_post) { @post = post }

    get :show, params: { id: post.slug }

    assert_response :success
    assert_select "h1", count: 1, text: title
    assert_select ".post-content table th", text: "Groups"
    assert_select '.post-content table td a[href="/products/base-oil"]', text: "II & III"
    schemas = css_select('script[type="application/ld+json"]').map { |node| JSON.parse(node.text) }
    article = schemas.find { |schema| schema["@type"] == "Article" }
    assert_equal title, article.fetch("headline")
  end
end
