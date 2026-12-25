require "test_helper"

class BitumenPackingComparisonTest < ActionView::TestCase
  {
    "bitutainer" => [ "bulk", "Bulk" ],
    "bulk" => [ "bitutainer", "Bitutainer" ],
    "jumbo-bags" => [ "new-steel-drums", "New Steel Drums" ],
    "new-steel-drums" => [ "jumbo-bags", "Jumbo Bags" ]
  }.each do |source, (target, label)|
    test "#{source} links directly to #{target} and keeps the packing index" do
      show_packing(source, target, label)
      assert_select ".packing-explore-text a", count: 1
      assert_select ".packing-explore-text a[href='/packings/#{target}']", text: "#{label} for bitumen transport"
      assert_select ".packing-explore-link[href='/packings']", count: 1
    end
  end

  test "a missing destination leaves the general packing navigation intact" do
    show_packing("bitutainer", "other", "Other")
    assert_select ".packing-explore-text a", count: 0
    assert_select ".packing-explore-link[href='/packings']", count: 1
  end

  test "a wax packing never recommends bitumen transport" do
    show_packing("paraffin-wax-carton", "bulk", "Bulk")
    assert_select ".packing-explore-text a", count: 0
  end

  test "a product-specific URL does not imply compatibility with another packing" do
    @product = Product.new(slug: "slack-wax")
    show_packing("bulk", "bitutainer", "Bitutainer")
    assert_select ".packing-explore-text a", count: 0
  end

  private

  def show_packing(source, target, label)
    @packing = Packing.new(slug: source, name: source.titleize)
    view.define_singleton_method(:related_articles) { |*, **| nil }
    # Supply only the destination without persisting records.
    row = [ -1, target, label ].map { |value| Packing.connection.quote(value) }.join(", ")
    Packing.from("(VALUES (#{row})) AS packings(id, slug, name)").scoping do
      render template: "packings/show"
    end
  end
end
