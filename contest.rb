# frozen_string_literal: true

class Contest < ApplicationRecord
  STATUSES = %w[draft published closed].freeze

  has_many :candidates, dependent: :destroy, inverse_of: :contest
  has_many :votes, dependent: :destroy, inverse_of: :contest

  validates :name, presence: true
  validates :year, presence: true,
                   numericality: { only_integer: true, greater_than_or_equal_to: 2000, less_than_or_equal_to: 9999 },
                   uniqueness: true
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :candidates_per_page, presence: true,
                                  numericality: { only_integer: true, greater_than: 0 }
  validates :total_candidates, presence: true,
                               numericality: { only_integer: true, greater_than: 0 }

  scope :published, -> { where(status: "published") }
  scope :latest_first, -> { order(year: :desc) }

  def published?
    status == "published"
  end

  def closed?
    status == "closed"
  end
end
