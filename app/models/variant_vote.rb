class VariantVote < ApplicationRecord
  belongs_to :video
  belongs_to :variant
  belongs_to :voting_round

  validates :voter_name, presence: true
  validates :variant_id, uniqueness: { scope: [ :voting_round_id, :voter_name ] }
  validates :position, presence: true, numericality: { greater_than: 0 }
  validates :position, uniqueness: { scope: [ :voting_round_id, :voter_name ] }
end
