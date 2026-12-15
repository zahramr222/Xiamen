module GradeLinksHelper
  def public_grade_path(grade, product = grade.product)
    return grade_path(grade) unless product
    if grade.name.to_s.squish.casecmp?(product.name.to_s.squish) && product.single_named_grade == grade
      return product_path(product)
    end

    product_grade_path(product, grade)
  end
end
