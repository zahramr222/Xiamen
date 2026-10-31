class Product < ApplicationRecord
  extend FriendlyId


  friendly_id :slug, use: :slugged
  before_validation :normalize_slug

  has_many :grades, dependent: :nullify

  belongs_to :specification, optional: true

  has_many :product_tags, dependent: :destroy
  has_many :tags, through: :product_tags

  has_one_attached :image

  # Only a single grade with the same display name belongs on the product page.
  def single_named_grade
    candidates = grades.limit(2).to_a
    return nil unless candidates.one?

    grade = candidates.first
    grade if grade.name.to_s.squish.casecmp?(name.to_s.squish)
  end

  private

  def normalize_slug
    self.slug =
      if slug.present?
        slug.to_s.parameterize
      elsif name.present?
        name.to_s.parameterize
      end
  end
end
