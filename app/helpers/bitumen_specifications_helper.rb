module BitumenSpecificationsHelper
  BITUMEN_SPECIFICATIONS = [
    [ "oxidized-bitumen", "oxidized-bitumen-95-25", "Oxidized 95/25" ],
    [ "oxidized-bitumen", "oxidized-bitumen-85-25", "Oxidized 85/25" ],
    [ "penetration-bitumen", "bitumen-penetration-60-70", "Penetration 60/70" ],
    [ "cutback-bitumen", "cutback-bitumen-rapid-curing", "Cutback RC" ],
    [ "cutback-bitumen", "cutback-bitumen-medium-curing", "Cutback MC" ],
    [ "emulsion-bitumen", "bitumen-emulsion-crs-1", "Emulsion CRS-1" ],
    [ "emulsion-bitumen", "bitumen-emulsion-crs-2", "Emulsion CRS-2" ]
  ].freeze

  def bitumen_specification_links(*products)
    families = products.compact.index_by(&:slug)
    ids = families.values.filter_map(&:id)
    return [] if ids.empty?

    # Keep the specification HTML out of the sales page query.
    with_data = Specification.where("content ~ '[^[:space:]]'").select(:grade_id)
    grades = Grade.where(product_id: ids, slug: BITUMEN_SPECIFICATIONS.map(&:second), id: with_data)
      .select(:id, :product_id, :slug, :name).index_by { |grade| [ grade.product_id, grade.slug ] }

    BITUMEN_SPECIFICATIONS.filter_map do |family, slug, label|
      product = families[family]
      next unless product

      grade = grades[[ product.id, slug ]]
      next unless grade
      next if grade.name.to_s.squish.casecmp?(product.name.to_s.squish) && product.single_named_grade&.id == grade.id

      link_to label, product_grade_path(product, grade, anchor: "specification"), class: "text-decoration-underline"
    end
  end
end
