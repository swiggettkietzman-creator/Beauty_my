# frozen_string_literal: true

class PhoneVerification < ApplicationRecord
  PURPOSES = %w[signup update_phone].freeze
  HK_MOBILE_FORMAT = /\A\+852[456789]\d{7}\z/
  RESEND_INTERVAL = 30.seconds
  DEFAULT_TTL = 10.minutes
  MAX_ATTEMPTS = 5

  before_validation :set_default_times, on: :create

  validates :phone_number, presence: true, format: { with: HK_MOBILE_FORMAT }
  validates :purpose, presence: true, inclusion: { in: PURPOSES }
  validates :code_digest, presence: true
  validates :last_sent_at, presence: true
  validates :expires_at, presence: true
  validates :attempts_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :latest_first, -> { order(created_at: :desc) }
  scope :available, -> { where(consumed_at: nil) }

  def expired?
    expires_at <= Time.current
  end

  def verified?
    verified_at.present?
  end

  def consumed?
    consumed_at.present?
  end

  def resend_too_soon?
    last_sent_at.present? && last_sent_at > RESEND_INTERVAL.ago
  end

  def can_attempt?
    !expired? && !consumed? && attempts_count < MAX_ATTEMPTS
  end

  def verify!(plain_code)
    return false unless can_attempt?

    increment!(:attempts_count)

    if ActiveSupport::SecurityUtils.secure_compare(code_digest, plain_code.to_s)
      update!(verified_at: Time.current)
      true
    else
      false
    end
  end

  def consume!
    update!(consumed_at: Time.current)
  end

  private

  def set_default_times
    now = Time.current
    self.last_sent_at ||= now
    self.expires_at ||= now + DEFAULT_TTL
  end
end
