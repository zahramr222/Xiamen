module ProductsHelper
  BITUMEN_APPLICATIONS = {
    "bitumen-road-construction-applications" => "Road construction",
    "bitumen-waterproofing-membranes-coatings" => "Waterproofing",
    "bitumen-roofing-systems-installation-maintenance" => "Roofing"
  }.freeze

  def bitumen_application_links
    Post.where(post_type: "Applications")
      .in_order_of(:slug, BITUMEN_APPLICATIONS.keys)
      .pluck(:slug)
      .map { |slug| link_to BITUMEN_APPLICATIONS.fetch(slug), post_path(slug), class: "bitumen-product-link" }
  end
end
