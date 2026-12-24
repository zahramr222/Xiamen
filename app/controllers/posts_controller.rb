class PostsController < ApplicationController
  before_action :set_post, only: %i[show edit update destroy]
  before_action :authenticate_user!, only: %i[new create edit update destroy]

  def index
    @reports = Post.reports
    .by_publication_date
    .limit(4)

    @articles = Post.where(post_type: "Articles")
    .by_publication_date
    .limit(4)

    @news = Post.where(post_type: "News")
    .by_publication_date
    .limit(4)

    @applications = Post.where(post_type: "Applications")
    .by_publication_date
    .limit(4)

    @current_type = params[:type].to_s.downcase

    @posts_scope =
    case @current_type
    when "reports"
      Post.where(post_type: "Reports")

    when "articles"
      Post.where(post_type: "Articles")

    when "news"
      Post.where(post_type: "News")

    when "applications"
      Post.where(post_type: "Applications")

    else
      Post.all
    end

    @posts_scope = @posts_scope.by_publication_date

    @pagy, @posts = pagy(
      @posts_scope,
      limit: 9
      )

    page_title = posts_index_meta_title
    page_description = posts_index_meta_description

    page_url = "#{request.base_url}#{request.path}"

    set_meta_tags(
      title: page_title,

      description: page_description,

      og: {
        title: "#{page_title} | Global Synergy",
        description: page_description,
        type: "website",
        url: page_url,
        site_name: "Global Synergy"
      },

      twitter: {
        card: "summary_large_image",
        title: "#{page_title} | Global Synergy",
        description: page_description
      }
      )

    @breadcrumbs = [
      { label: "Insights" }
    ]
  end

  def show
    if params[:id].to_s != @post.slug.to_s
      redirect_to post_path(@post), status: :moved_permanently
    end

    set_record_meta_tags(@post)

    # Get related posts based on tags, title, and summary
    @related_posts = find_related_posts(@post)

    @breadcrumbs = [
      { label: "Posts", path: posts_path },
      { label: @post.title }
    ]
  end

  def new
    @post = Post.new
    @tag_names = ""
  end

  def edit
    @tag_names = @post.tags.pluck(:name).join(", ")
  end

  def create
    @post = Post.new(post_params)

    if @post.save
      save_tags
      redirect_to @post, notice: "Post created successfully."
    else
      @tag_names = params[:tag_names]
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @post.update(post_params)
      @post.tags.clear
      save_tags
      redirect_to @post, notice: "Post updated successfully."
    else
      @tag_names = params[:tag_names]
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy
    redirect_to posts_path, notice: "Post deleted successfully."
  end

  private

  def set_post
    @post = Post.friendly.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    normalized_slug = params[:id].to_s.parameterize

    @post = Post.find_by(slug: normalized_slug)

    if @post
      redirect_to post_path(@post), status: :moved_permanently
    elsif params[:id].to_s.match?(/\A\d+\z/)
      @post = Post.find_by(id: params[:id])

      if @post
        redirect_to post_path(@post), status: :moved_permanently
      else
        raise ActiveRecord::RecordNotFound
      end
    else
      raise ActiveRecord::RecordNotFound
    end
  end

  def post_params
    params.require(:post).permit(
      :title,
      :slug,
      :content,
      :post_type,
      :image,
      :summery,
      :meta_title,
      :meta_description,
      :published_at
    )
  end

  def save_tags
    return if params[:tag_names].blank?

    tag_names = params[:tag_names]
    .split(",")
    .map(&:strip)
    .reject(&:blank?)
    .uniq

    tag_names.each do |tag_name|
      tag = Tag.where("LOWER(name) = ?", tag_name.downcase)
      .first_or_create!(name: tag_name)
      @post.tags << tag unless @post.tags.exists?(tag.id)
    end
  end

  # These comparisons share generic title words across unrelated product families.
  TECHNICAL_GUIDES = {
    "crs-1-vs-crs-2-differences-applications-selection" => %w[bitumen-road-construction-applications],
    "bitumen-road-construction-applications" => %w[
      crs-1-vs-crs-2-differences-applications-selection
      penetration-grade-bitumen-properties-grades-selection
    ],
    "rubber-process-oil-rpo-types-applications" => %w[tdae-dae-mes-trae-rubber-process-oils-guide],
    "tdae-dae-mes-trae-rubber-process-oils-guide" => %w[rubber-process-oil-rpo-types-applications]
  }.freeze

  def find_related_posts(post, limit: 3)
    if (guides = TECHNICAL_GUIDES[post.slug])
      return Post.articles.in_order_of(:slug, guides).limit(limit).to_a
    end

    generic_tags = %w[
      articles applications reports news
      industry products petroleum
      market markets industrial
    ]

    stop_words = %w[
      the and for with from into about
      this that are was were has have
      oil oils global market markets
      report reports guide overview
      industry industrial
    ]

    tokenize = lambda do |text|
      text.to_s.downcase
          .scan(/[a-z0-9]+/)
          .reject { |word| word.length < 4 || stop_words.include?(word) }
          .uniq
    end

    current_tags = post.tags.map { |tag| tag.name.downcase.strip }
    current_words = tokenize.call("#{post.title} #{post.summery}")

    candidates = Post
      .where.not(id: post.id)
      .includes(:tags)
      .to_a

    ranked = candidates.filter_map do |candidate|
      tags = candidate.tags.map { |tag| tag.name.downcase.strip }
      shared_tags = current_tags & tags

      specific_tags = shared_tags.reject { |tag| generic_tags.include?(tag) }
      general_tags = shared_tags & generic_tags

      title_matches = (
        current_words & tokenize.call(candidate.title)
      ).size

      summary_matches = (
        current_words & tokenize.call(candidate.summery)
      ).size

      next if specific_tags.empty? && title_matches.zero?

      score =
        specific_tags.size * 20 +
        general_tags.size * 2 +
        title_matches * 5 +
        summary_matches

      score += 2 if candidate.post_type == post.post_type

      [candidate, score]
    end

    ranked
      .sort_by { |candidate, score| [-score, -candidate.id] }
      .first(limit)
      .map(&:first)
  end

  def normalize_slug
    self.slug = slug.to_s.parameterize if slug.present?
  end

  def posts_index_meta_title
    case @current_type
    when "reports"
      "Bitumen Market Reports"
    when "articles"
      "Industry Articles"
    when "news"
      "Industry News"
    when "applications"
      "Bitumen & Petroleum Applications"
    else
      "Insights, Reports & Industry Updates"
    end
  end

  def posts_index_meta_description
    case @current_type
    when "reports"
      "Explore Global Synergy's latest bitumen market reports, pricing developments, supply conditions and international trade insights."
    when "articles"
      "Read Global Synergy's latest articles covering bitumen, petroleum products, specifications, applications and international markets."
    when "news"
      "Stay updated with the latest bitumen, petroleum and international industry news from Global Synergy."
    when "applications"
      "Explore applications of bitumen and petroleum products across road construction, infrastructure and industrial sectors."
    else
      "Explore Global Synergy's latest bitumen market reports, industry articles, news and product application insights."
    end
  end
end
