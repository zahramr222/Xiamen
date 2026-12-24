# Renders the existing packing show template with a product-specific URL.
# No data duplication: the same Packing record can belong to several products.
class ProductPackingsController < PackingsController
  prepend_before_action :verify_product_packing!, only: :show

  def show
    super
    return if performed?

    # The packing record can be shared by different products. Keep a single
    # canonical URL for search engines while showing the product-scoped URL
    # to visitors who came from the product page.
    set_meta_tags(canonical: packing_url(@packing))

    @breadcrumbs = [
      { label: "Products", path: products_path },
      { label: @product.name, path: product_path(@product) },
      { label: @packing.name, path: packing_path(@packing) }
    ]

    render template: "packings/show"
  end

  private

  def verify_product_packing!
    product = Product.friendly.find(params[:product_id])
    packing = Packing.find_by(slug: params[:id].to_s.parameterize) if Packing.column_names.include?("slug")
    packing ||= Packing.find_by(id: params[:id]) if params[:id].to_s.match?(/\A\d+\z/)

    unless packing && packing.grades.where(product_id: product.id).exists?
      raise ActiveRecord::RecordNotFound
    end

    @product = product
    canonical_path = product_packing_path(product, packing)
    return redirect_to canonical_path, status: :moved_permanently if request.path != canonical_path
  end
end
