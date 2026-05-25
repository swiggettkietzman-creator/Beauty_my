# frozen_string_literal: true

class Candidate < ApplicationRecord
  belongs_to :contest, inverse_of: :candidates

  has_many :candidate_pictures, dependent: :destroy, inverse_of: :candidate
  has_many :votes, dependent: :restrict_with_error, inverse_of: :candidate
  has_many :voters, through: :votes

  validates :display_order, presence: true,
                            numericality: { only_integer: true, greater_than: 0 },
                            uniqueness: { scope: :contest_id }

  validates :name, presence: true, length: { maximum: 200 }
  validates :age, presence: true,
                  numericality: { only_integer: true, greater_than: 0 }
  validates :video_url, presence: true
  validates :introduction_html, presence: true
  validates :votes_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  validate :introduction_plain_text_within_1000_words
  validate :pictures_count_not_exceed_20

  scope :ordered_for_listing, -> { order(display_order: :asc) }

  def voting_status_for(voter, contest = self.contest)
    vote = voter&.vote_for(contest)

    {
      has_voted: vote.present?,
      voted_for_candidate: vote&.candidate_id == id,
      can_vote: voter.present? && vote.blank? && contest.published?
    }
  end

  private

  def introduction_plain_text_within_1000_words
    return if introduction_html.blank?

    plain_text = ActionView::Base.full_sanitizer.sanitize(introduction_html)
    word_count = plain_text.scan(/\S+/).size

    errors.add(:introduction_html, "must be within 1000 words") if word_count > 1000
  end

  def pictures_count_not_exceed_20
    return unless candidate_pictures.size > 20

    errors.add(:candidate_pictures, "cannot exceed 20 pictures")
  end
end
