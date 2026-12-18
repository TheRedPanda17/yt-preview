class RoundExclusion < ApplicationRecord
  EXCLUDABLE_TYPES = %w[Variant TitleThumbnailPair].freeze

  belongs_to :voting_round
  belongs_to :excludable, polymorphic: true

  validates :excludable_type, inclusion: { in: EXCLUDABLE_TYPES }
  validates :excludable_id, uniqueness: { scope: [ :voting_round_id, :excludable_type ] }
end
