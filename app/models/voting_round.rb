class VotingRound < ApplicationRecord
  STATUSES = %w[open closed].freeze

  belongs_to :video
  has_many :variant_votes, dependent: :destroy
  has_many :pair_votes, dependent: :destroy
  has_many :top_picks, dependent: :destroy
  has_many :round_exclusions, dependent: :destroy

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

  def supports_soft_removal?
    number > 1
  end

  def excluded?(record)
    round_exclusions.exists?(excludable: record)
  end

  def excluded_variant_ids
    exclusion_ids_for("Variant")
  end

  def excluded_pair_ids
    exclusion_ids_for("TitleThumbnailPair")
  end

  def exclude!(record)
    transaction do
      round_exclusions.find_or_create_by!(excludable: record)
      clear_votes_for_excludable!(record)
    end
  end

  def restore!(record)
    round_exclusions.where(excludable: record).delete_all
  end

  private

  def exclusion_ids_for(type)
    if round_exclusions.loaded?
      round_exclusions.select { |exclusion| exclusion.excludable_type == type }.map(&:excludable_id)
    else
      round_exclusions.where(excludable_type: type).pluck(:excludable_id)
    end
  end

  def clear_votes_for_excludable!(record)
    case record
    when Variant
      variant_votes.where(variant_id: record.id).delete_all
      pair_votes.where(variant_id: record.id).delete_all
      pair_ids = record.title_thumbnail_pairs.select(:id)
      top_picks.where(title_thumbnail_pair_id: pair_ids).delete_all
    when TitleThumbnailPair
      pair_votes.where(title_thumbnail_pair_id: record.id).delete_all
      top_picks.where(title_thumbnail_pair_id: record.id).delete_all
    else
      raise ArgumentError, "Unsupported excludable: #{record.class.name}"
    end
  end
end
