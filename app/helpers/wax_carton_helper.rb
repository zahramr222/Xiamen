module WaxCartonHelper
  def wax_carton_grade_links(packing, grades)
    return [] unless packing.slug == "paraffin-wax-carton"

    candidates = grades.select do |grade|
      grade.product&.slug == "semi-refined-paraffin-wax" && grade.name.present? && grade.slug.present?
    end.uniq(&:id)

    # Check all destinations without loading the specification tables on the carton page.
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
