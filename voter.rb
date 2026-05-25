# frozen_string_literal: true

class Voter < ApplicationRecord
  has_secure_password

  GENDERS = %w[male female].freeze
  USERNAME_FORMAT = /\A[a-zA-Z0-9]+\z/
  HK_MOBILE_FORMAT = /\A\+852[456789]\d{7}\z/

  has_many :votes, dependent: :destroy, inverse_of: :voter
  has_many :voted_candidates, through: :votes, source: :candidate

  before_validation :normalize_phone_number

  validates :username, presence: true,
                       length: { minimum: 6, maximum: 20 },
                       format: { with: USERNAME_FORMAT },
                       uniqueness: { case_sensitive: false }

  validates :phone_number, presence: true,
                           format: { with: HK_MOBILE_FORMAT },
                           uniqueness: true

  validates :gender, presence: true, inclusion: { in: GENDERS }

  validates :year_of_birth, presence: true,
                            numericality: {
                              only_integer: true,
                              greater_than_or_equal_to: 1900,
                              less_than_or_equal_to: 9999
                            }

  def voted_in?(contest)
    votes.exists?(contest: contest)
  end

  def vote_for(contest)
    votes.includes(:candidate).find_by(contest: contest)
  end

  private

  def normalize_phone_number
    return if phone_number.blank?

    digits = phone_number.to_s.gsub(/\D/, "")
    self.phone_number =
      if digits.start_with?("852") && digits.length == 11
        "+#{digits}"
      elsif digits.length == 8
        "+852#{digits}"
      else
        phone_number
      end
  end
end
