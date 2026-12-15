class ApplicationController < ActionController::Base

  before_action :redirect_www_to_apex, if: :www_host_request?

  private def www_host_request?
    Rails.env.production? &&
      request.host == "www.globalsynergy-co.org" &&
      (request.get? || request.head?)
  end

  private def redirect_www_to_apex
    redirect_to(
      "https://globalsynergy-co.org#{request.fullpath}",
      status: :moved_permanently,
      allow_other_host: true
    )
  end

  include Pagy::Method


# Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
allow_browser versions: :modern

# Changes to the importmap will invalidate the etag for HTML responses
stale_when_importmap_changes

before_action :set_noindex_for_private_pages

before_action :load_navigation

private

def set_noindex_for_private_pages
  if devise_controller?
    set_meta_tags robots: "noindex,follow"
  end
end

def load_navigation
  bitumen_names = [
    "Oxidized Bitumen",
    "Penetration Bitumen",
    "Cutback Bitumen",
    "Emulsion Bitumen"
  ]


  # =====================================================
  # BITUMEN PRODUCTS
  # =====================================================

  bitumen_products = Product
  .includes(:grades)
  .where(name: bitumen_names)


  # Keep the exact order we want in the header

  @nav_bitumen_products =
  bitumen_names.filter_map do |name|
    bitumen_products.find do |product|
      product.name == name
    end
  end


  # =====================================================
  # OTHER PRODUCTS
  # =====================================================

  @nav_products = Product
  .where.not(name: bitumen_names)
  .order(:name)
end

def set_record_meta_tags(record)
  @buyer_guide = BuyerGuide.for(record)
  record_name =
  if record.respond_to?(:name)
    record.name
  elsif record.respond_to?(:title)
    record.title
  else
    "Global Synergy"
  end

  meta_title =
  if @buyer_guide
    @buyer_guide.fetch(:title)
  elsif record.respond_to?(:meta_title) && record.meta_title.present?
    record.meta_title
  else
    record_name
  end

  # Normalize stored titles so the global site name is not repeated.
  meta_title = meta_title.sub(/\s*\|\s*Global Synergy\s*\z/i, "").strip
  full_title = "#{meta_title} | Global Synergy"

  meta_description =
  if @buyer_guide
    @buyer_guide.fetch(:description)
  elsif record.respond_to?(:meta_description) && record.meta_description.present?
    record.meta_description
  else
    "Explore #{record_name} from Global Synergy, a reliable supplier and exporter of bitumen and petroleum products."
  end

  page_url = "#{request.base_url}#{request.path}"

  image_url =
  if record.respond_to?(:image) && record.image.attached?
    url_for(record.image)
  end

  set_meta_tags(
    title: meta_title,
    description: meta_description,
    canonical: page_url,

    og: {
      title: full_title,
      description: meta_description,
      type: "website",
      url: page_url,
      image: image_url,
      site_name: "Global Synergy"
    },

    twitter: {
      card: "summary_large_image",
      title: full_title,
      description: meta_description,
      image: image_url
    }
    )
end
end
