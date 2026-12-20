module PostsHelper
  # Other /grades/ paths include editorial redirects that do not point to a grade.
  DIRECT_GRADE_SLUGS = %w[
    base-oil-sn-150 base-oil-sn-500 rpo
    standard-paraffin-wax unbleached-paraffin-wax
    bitumen-penetration-60-70 bitumen-penetration-80-100
  ].freeze

  def post_body_html(content)
    # Use the same tag list during both passes so simple_format keeps table cells.
    formatted = simple_format(content, {}, sanitize_options: { tags: ApplicationHelper::CONTENT_TAGS })
    return safe_content_html(formatted) unless formatted.include?("/grades/")

    fragment = Nokogiri::HTML5.fragment(formatted)
    links = fragment.css('a[href^="/grades/"]').filter_map do |anchor|
      slug = anchor["href"][/\A\/grades\/([a-z0-9-]+)\z/, 1]
      [ anchor, slug ] if DIRECT_GRADE_SLUGS.include?(slug)
    end
    return safe_content_html(formatted) if links.empty?

    paths = article_grades(links.map(&:last).uniq).to_h { |grade| [ grade.slug, public_grade_path(grade) ] }
    return safe_content_html(formatted) if paths.empty?

    links.each do |anchor, slug|
      anchor["href"] = paths[slug] if paths.key?(slug)
    end
    safe_content_html(fragment.to_html)
  end

  private

  def article_grades(slugs)
    Grade.includes(:product).where(slug: slugs)
  end
end
