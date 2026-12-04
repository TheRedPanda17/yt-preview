class VoteFeedback < ApplicationRecord
  belongs_to :video
  belongs_to :voting_round

  validates :voter_name, presence: true, uniqueness: { scope: :voting_round_id }
  validates :interest_score, presence: true, inclusion: { in: 1..10 }
end
