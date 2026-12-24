require "test_helper"

class RelatedTechnicalGuidesTest < ActionController::TestCase
  tests PostsController
  include Devise::Test::ControllerHelpers

  CRS = "crs-1-vs-crs-2-differences-applications-selection"
  ROAD = "bitumen-road-construction-applications"
  PAVING = "penetration-grade-bitumen-properties-grades-selection"
  RPO = "rubber-process-oil-rpo-types-applications"
  EXTRACTS = "tdae-dae-mes-trae-rubber-process-oils-guide"

  test "CRS readers get road applications instead of oil articles sharing selection terms" do
    show_guide(CRS, "CRS selection and applications", [
      [ RPO, "Rubber oil selection and applications", "Articles" ],
      [ ROAD, "Bitumen in road construction", "Applications" ]
    ])
    assert_guides ROAD
  end

  test "road construction points to the CRS comparison and the paving guide in order" do
    show_guide(ROAD, "Road construction", [
      [ PAVING, "Paving grades", "Articles" ],
      [ CRS, "Emulsion selection", "Articles" ],
      [ "roofing", "Roof construction", "Applications" ]
    ])
    assert_guides CRS, PAVING
  end

  [ [ RPO, EXTRACTS ], [ EXTRACTS, RPO ] ].each do |source, target|
    test "#{source} offers its technical companion without archived forecasts" do
      show_guide(source, "Rubber process oil selection", [
        [ target, "Rubber process oil types", "Articles" ],
        [ "forecast", "Rubber process oil forecast", "Reports" ]
      ])
      assert_guides target
    end
  end

  test "a reclassified guide is skipped without losing another current guide" do
    show_guide(ROAD, "Road construction", [
      [ CRS, "Road construction", "News" ],
      [ PAVING, "Paving grades", "Articles" ]
    ])
    assert_guides PAVING
  end

  test "a missing companion leaves no empty section or sidebar fragment" do
    show_guide(RPO, "Rubber selection", [ [ "other", "Unrelated selection", "Reports" ] ])
    assert_select "#related", count: 0
    assert_select 'a[href="#related"]', count: 0
  end

  test "other guides retain the existing title matching" do
    show_guide("other", "Sample membrane", [ [ "membrane", "Membrane storage", "Articles" ] ])
    assert_guides "membrane"
  end

  private

  def show_guide(slug, title, candidates)
    type = slug == ROAD ? "Applications" : "Articles"
    post = Post.new(id: -100, slug: slug, title: title, post_type: type, created_at: Time.current, updated_at: Time.current)
    post.define_singleton_method(:publication_date) { created_at }
    @controller.define_singleton_method(:set_post) { @post = post }

    # Exercise Active Record ordering on synthetic rows without writing fixtures.
    rows = candidates.each_with_index.map do |values, index|
      fields = values.map { |value| Post.connection.quote(value) }
      "(-#{index + 1}, #{fields.join(', ')}, '', NULL::timestamp, CURRENT_TIMESTAMP)"
    end
    columns = "id, slug, title, post_type, summery, published_at, created_at"
    Post.from("(VALUES #{rows.join(', ')}) AS posts(#{columns})").scoping do
      get :show, params: { id: slug }
    end
    assert_response :success
  end

  def assert_guides(*slugs)
    assert_equal slugs.map { |slug| post_path(slug) }, css_select("#related a").map { |a| a["href"] }
  end
end
