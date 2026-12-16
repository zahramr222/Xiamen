require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "bitumen selection page keeps its canonical and describes grades and packing" do
    host! "globalsynergy-co.org"
    https!
    get bitumen_products_path, params: { utm_source: "test" }

    assert_response :success
    assert_select 'link[rel="canonical"][href="https://globalsynergy-co.org/products/bitumen"]', count: 1
    assert_select "h1", text: "Compare Bitumen Types and Grades", count: 1
    title = "Bitumen Supplier & Exporter | Grades & Packing | Global Synergy"
    assert_select "title", text: title
    assert_equal title, css_select('meta[property="og:title"]').sole["content"]
    description = css_select('meta[name="description"]').sole["content"]
    assert_match(/penetration, oxidized, cutback and emulsion bitumen/, description)
    assert_equal description, css_select('meta[name="twitter:description"]').sole["content"]
    assert_select '.bitumen-pricing a[href="/packings"]', text: "packing options"
    assert_select '.bitumen-pricing a[href="/supply-chain"]', text: "shipment coordination"
  end

  test "bitumen cards name each grade range and keep the catalog fallback" do
    types = %w[oxidized penetration cutback emulsion]
    products = types.to_h { |type| [ :"#{type}_bitumen", Product.new(slug: "#{type}-bitumen") ] }
    html = ProductsController.render(template: "products/bitumen", layout: false, assigns: products)
    links = Nokogiri::HTML.fragment(html).css(".bitumen-product-link")
    assert_equal types.size, links.size
    types.each do |type|
      link = links.find { |node| node["href"] == "/products/#{type}-bitumen" }
      assert_equal "#{type.capitalize} grades", link.text.squish
    end

    fallback = ProductsController.render(template: "products/bitumen", layout: false)
    assert_equal 4, Nokogiri::HTML.fragment(fallback).css('.bitumen-product-link[href="/products"]').size
  end
end
