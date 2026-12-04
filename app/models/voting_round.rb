class VotingRound < ApplicationRecord
  STATUSES = %w[open closed].freeze

  belongs_to :video
  has_many :variant_votes, dependent: :destroy
  has_many :pair_votes, dependent: :destroy
  has_many :top_picks, dependent: :destroy
  has_many :vote_feedbacks, dependent: :destroy

  validates :number, presence: true, uniqueness: { scope: :video_id },
                     numericality: { only_integer: true, greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { order(:number) }
  scope :open_rounds, -> { where(status: "open") }
  scope :closed_rounds, -> { where(status: "closed") }

  def open?
    status == "open"
  end

  def closed?
    status == "closed"
  end

  def label
    "Round #{number}"
  end
end
