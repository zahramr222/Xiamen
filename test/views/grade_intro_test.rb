require "test_helper"

class GradeIntroTest < ActionView::TestCase
  setup do
    @grade = Grade.new(name: "Sample grade", slug: "sample-grade", meta_description: "Uses in chemical manufacturing.")
  end

  test "a missing summary falls back to the grade description as escaped text" do
    @grade.meta_description = "Chemical processes & <strong>applications</strong>"
    render_intro
    assert_select ".product-show-subtitle", text: @grade.meta_description
    assert_select ".product-show-subtitle strong", count: 0
  end

  test "the editor's summary takes precedence" do
    @grade.define_singleton_method(:summary) { "Custom summary" }
    render_intro
    assert_select ".product-show-subtitle", text: "Custom summary"
  end

  test "an existing buyer guide uses the same description as the page metadata" do
    @buyer_guide = { description: "Reviewed grade description.", text: "Review the batch certificate." }
    render_intro
    assert_select ".product-show-subtitle", text: @buyer_guide.fetch(:description)
  end

  test "blank descriptions do not imply a particular application or shipping promise" do
    @grade.meta_description = " "
    render_intro
    assert_select ".product-show-subtitle", text: "Contact us about Sample grade for your application."
  end

  private

  def render_intro
    render template: "grades/show"
  end
end
