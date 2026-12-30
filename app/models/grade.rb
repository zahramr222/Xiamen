class Grade < ApplicationRecord
  extend FriendlyId
  friendly_id :slug, use: :slugged
  before_validation :normalize_slug

  has_many :specifications, dependent: :nullify

  has_many :grade_packings
  has_many :packings, through: :grade_packings

  belongs_to :product, optional: true


  has_many :grade_tags, dependent: :destroy
  has_many :tags, through: :grade_tags

  has_one_attached :image
  has_one_attached :msds_file

  SPECIFICATION_PAIRS = {
    "oxidized-bitumen" => %w[oxidized-bitumen-95-25 oxidized-bitumen-85-25],
    "semi-refined-paraffin-wax" => %w[standard-paraffin-wax unbleached-paraffin-wax],
    "cutback-bitumen" => %w[cutback-bitumen-rapid-curing cutback-bitumen-medium-curing]
  }.freeze

  def comparison_grade
    pair = SPECIFICATION_PAIRS[product&.slug]
    return unless pair&.include?(slug) && specifications.any? { |spec| spec.content.present? }

    other = product.grades.find_by(slug: (pair - [ slug ]).first)
    return if other&.name.blank?

    other if other.specifications.any? { |spec| spec.content.present? }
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
