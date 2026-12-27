module PackingArticlesHelper
  BITUMEN_PACKINGS = %w[bitutainer jumbo-bags new-steel-drums].freeze
  PROCUREMENT_REPORT = "bitumen-procurement-specifications-supply-risks".freeze
  PACKING_GUIDES = [
    PROCUREMENT_REPORT,
    "penetration-grade-bitumen-properties-grades-selection",
    "bitumen-road-construction-applications"
  ].freeze

  def related_packing_articles(packing, product: nil, limit: 3, **options)
    if product || !BITUMEN_PACKINGS.include?(packing.slug)
      return related_articles(packing, limit: limit, **options)
    end

    posts = find_related_posts(packing, limit)
    if posts.blank?
      posts = Post.articles.or(Post.reports.where(slug: PROCUREMENT_REPORT))
        .in_order_of(:slug, PACKING_GUIDES).limit(limit).to_a
      options[:description] = "Guides to bitumen procurement, grade selection and road applications."
    end
    return if posts.empty?

    related_articles(packing, posts: posts, **options)
  end
end
