# frozen_string_literal: true

class Vote < ApplicationRecord
  belongs_to :contest, inverse_of: :votes
  belongs_to :voter, inverse_of: :votes
  belongs_to :candidate, inverse_of: :votes, counter_cache: true

  validates :voter_id, uniqueness: {
    scope: :contest_id,
    message: "has already voted in this contest"
  }

  validate :candidate_must_belong_to_same_contest
  validate :contest_must_be_published

  private

  def candidate_must_belong_to_same_contest
    return if candidate.blank? || contest.blank?

    errors.add(:candidate, "must belong to the same contest") if candidate.contest_id != contest_id
  end

  def contest_must_be_published
    return if contest.blank?

    errors.add(:contest, "is not open for voting") unless contest.published?
  end
end
