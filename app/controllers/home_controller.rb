class HomeController < ApplicationController
  def index
    @reports = Post.reports
                   .order(updated_at: :desc)
                   .limit(4)

    @articles = Post.articles
                    .order(updated_at: :desc)
                    .limit(2)

    product_names = [
      "Paraffin Wax",
      "Base Oil",
      "RPO",
      "Slack Wax",
      "Foots Oil"
    ]

    products_by_name = Product.where(name: product_names).index_by(&:name)
    @products = product_names.filter_map { |name| products_by_name[name] }

    preview_image = {
      _: helpers.image_url("/images/bitumen.webp"),
      alt: "Rows of black drums beside bitumen storage tanks"
    }

    set_meta_tags(
      title: "Bitumen Supplier & Exporter",
      description: "Global Synergy is a bitumen supplier and exporter. Compare grades and packing options, explore base oil and waxes, or request a quote.",

      og: {
        title: :full_title,
        description: :description,
        image: preview_image,
        type: "website",
        url: :canonical,
        site_name: :site
      },

      twitter: {
        card: "summary_large_image",
        title: :full_title,
        description: :description,
        image: preview_image
      }
    )
  end
end
