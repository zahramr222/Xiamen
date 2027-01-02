require "test_helper"

class SupplyChainPackagingTest < ActionDispatch::IntegrationTest
  test "supply chain has one main landmark containing the packaging section" do
    get supply_chain_path
    assert_response :success
    assert_select "main", count: 1
    assert_select "main .supply-page h1", count: 1
    assert_select "main .supply-page #packaging a[href='/packings']", count: 1
  end

  test "existing options link to their standalone packing pages in display order" do
    visit_with_packings("jumbo-bags", "bulk", "new-steel-drums")
    links = css_select("#packaging .supply-packaging__options a")
    assert_equal [ "New Steel Drums", "Jumbo Bags" ], links.map(&:text)
    assert_equal %w[/packings/new-steel-drums /packings/jumbo-bags], links.map { |a| a["href"] }
  end

  test "missing destinations keep their label without a broken link" do
    visit_with_packings("jumbo-bags")
    assert_select "#packaging .supply-packaging__options", text: /New Steel Drums/
    assert_select "#packaging .supply-packaging__options a", count: 1, text: "Jumbo Bags"
    assert_select "#packaging a[href='/packings/new-steel-drums']", count: 0
    assert_select "#packaging a[href='/packings']", count: 1
  end

  private

  def visit_with_packings(*slugs)
    # Keep the catalogue synthetic without persisting any packing records.
    rows = slugs.map { |slug| "(#{Packing.connection.quote(slug)})" }.join(", ")
    Packing.from("(VALUES #{rows}) AS packings(slug)").scoping do
      get supply_chain_path
      assert_response :success
    end
  end
end
