module PackingGradeLinksHelper
  GRADE_FAMILY_BY_PACKING = {
    "paraffin-wax-carton" => "semi-refined-paraffin-wax",
    "new-steel-drums" => "penetration-bitumen",
    "jumbo-bags" => "penetration-bitumen",
    "bulk" => "penetration-bitumen",
    "bitutainer" => "penetration-bitumen"
  }.freeze

  def packing_grade_links(packing, grades, product: nil)
    family = GRADE_FAMILY_BY_PACKING[packing.slug]
    return [] unless family
    return [] if product && product.slug != family

    candidates = grades.select do |grade|
      grade.product&.slug == family && grade.name.present? && grade.slug.present?
    end.uniq(&:id)

    # Check the destinations without loading their tables on the packing page.
    specified = Specification.where(grade_id: candidates.map(&:id))
      .where("content ~ '[^[:space:]]'").distinct.pluck(:grade_id)

    candidates.sort_by(&:name).filter_map do |grade|
      next unless specified.include?(grade.id)

      path = public_grade_path(grade)
      next if path == product_path(grade.product)

      link_to grade.name, "#{path}#specification", class: "text-decoration-underline"
    end
  end
end
