module GradesHelper
  def related_grade_articles(grade, limit: 3, **options)
    slugs = grade_guide_slugs(grade)
    return related_articles(grade, limit: limit, **options) unless slugs

    posts = find_related_posts(grade, limit)
    posts = Post.articles.in_order_of(:slug, slugs).limit(limit).to_a if posts.blank?
    return if posts.empty?

    related_articles(grade, posts: posts, **options)
  end

  private

  def grade_guide_slugs(grade)
    case grade.product&.slug
    when "emulsion-bitumen"
      return unless %w[bitumen-emulsion-crs-1 bitumen-emulsion-crs-2].include?(grade.slug)

      %w[crs-1-vs-crs-2-differences-applications-selection bitumen-road-construction-applications]
    when "oxidized-bitumen"
      %w[bitumen-waterproofing-membranes-coatings bitumen-roofing-systems-installation-maintenance]
    when "semi-refined-paraffin-wax"
      %w[paraffin-wax-industrial-applications]
    end
  end
end
