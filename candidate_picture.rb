# frozen_string_literal: true

class CandidatePicture < ApplicationRecord
  belongs_to :candidate, inverse_of: :candidate_pictures

  validates :position, presence: true,
                       numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 20 },
                       uniqueness: { scope: :candidate_id }

  validates :image_url, presence: true
  validates :thumbnail_url, allow_blank: true, format: URI::DEFAULT_PARSER.make_regexp(%w[http https])
  validates :image_url, format: URI::DEFAULT_PARSER.make_regexp(%w[http https])

  scope :ordered, -> { order(position: :asc) }
end
