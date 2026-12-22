module GradeLinksHelper
  ARTICLE_GRADES = {
    "bitumen-procurement-specifications-supply-risks" => %w[oxidized-bitumen oxidized-bitumen-95-25],
    "bitumen-waterproofing-membranes-coatings" => %w[oxidized-bitumen oxidized-bitumen-95-25],
    "paraffin-wax-industrial-applications" => %w[semi-refined-paraffin-wax 1-to-3-oil-content]
  }.freeze

  def article_grade_link(post)
    family, slug = ARTICLE_GRADES[post.slug]
    return if slug.nil? || post.content.blank?

    product = Product.find_by(slug: family)
    return unless product

    grade = Grade.find_by(slug: slug, product_id: product.id)
    return if grade&.name.blank?

    path = public_grade_path(grade, product)
    return if post.content.include?(path) || post.content.include?("/grades/#{slug}")

    link_to grade.name, path
  end

  def public_grade_path(grade, product = grade.product)
    return grade_path(grade) unless product
    if grade.name.to_s.squish.casecmp?(product.name.to_s.squish) && product.single_named_grade == grade
      return product_path(product)
    end

    product_grade_path(product, grade)
  end
end
