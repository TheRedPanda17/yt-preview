class Video < ApplicationRecord
  STATUSES = %w[concept_planning voting ended].freeze

  belongs_to :admin_user
  has_many :concepts, -> { order(:position) }, dependent: :destroy
  has_many :variants, -> { order(:position) }, dependent: :destroy
  has_many :voting_rounds, -> { ordered }, dependent: :destroy
  has_many :variant_votes, dependent: :destroy
  has_many :vote_feedbacks, dependent: :destroy
  has_many :top_picks, dependent: :destroy
  has_many :video_shares, dependent: :destroy
  has_many :recipients, through: :video_shares

  validates :working_title, presence: true
  validates :share_token, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :generate_share_token, on: :create
  after_create :ensure_current_round!

  def concept_planning?
    status == "concept_planning"
  end

  def voting?
    status == "voting"
  end

  def ended?
    status == "ended"
  end

  def picked_concept
    concepts.find_by(picked: true)
  end

  def shuffled_concepts_for(voter_name)
    concepts.to_a.shuffle(random: Random.new(concept_shuffle_seed(voter_name)))
  end

  def current_round
    voting_rounds.open_rounds.reorder(number: :desc).first || voting_rounds.reorder(number: :desc).first
  end

  def latest_round
    voting_rounds.reorder(number: :desc).first
  end

  def ensure_current_round!
    latest_round || voting_rounds.create!(number: 1, status: "open")
  end

  def end_current_round!
    transaction do
      round = current_round
      round&.update!(status: "closed") if round&.open?
      update!(status: "ended")
    end
  end

  def reopen_current_round!
    transaction do
      round = latest_round
      raise ActiveRecord::RecordNotFound, "No voting round to reopen" unless round

      round.update!(status: "open") if round.closed?
      update!(status: "voting")
    end
  end

  def start_new_round!
    transaction do
      latest = latest_round
      latest.update!(status: "closed") if latest&.open?

      clear_ab_selections!

      voting_rounds.create!(number: next_round_number, status: "open")
      update!(status: "voting")
    end
  end

  def clear_votes_for!(voter_name, round: current_round)
    raise ArgumentError, "No voting round" unless round

    transaction do
      round.variant_votes.where(voter_name: voter_name).delete_all
      round.pair_votes.where(voter_name: voter_name).delete_all
      round.top_picks.where(voter_name: voter_name).delete_all
      # Interest/feedback stays on the video across rounds — not cleared with round votes.
      ConceptVote.where(concept_id: concepts.select(:id), voter_name: voter_name).delete_all
    end
  end

  def variants_for_round(round, excluded_variant_ids: nil)
    return variants.to_a unless round

    excluded_ids = (excluded_variant_ids || round.excluded_variant_ids).to_set
    variants.reject { |variant| excluded_ids.include?(variant.id) }
  end

  def pairs_for_variant_in_round(variant, round, excluded_pair_ids: nil)
    pairs = variant.title_thumbnail_pairs.to_a
    return pairs unless round

    excluded_ids = (excluded_pair_ids || round.excluded_pair_ids).to_set
    pairs.reject { |pair| excluded_ids.include?(pair.id) }
  end

  def all_pairs
    TitleThumbnailPair.joins(:variant).where(variants: { video_id: id }).order(:position)
  end

  def ab_selected_pairs
    all_pairs.where(ab_selected: true)
  end

  def ab_winner_pair
    all_pairs.find_by(ab_winner: true)
  end

  def clear_ab_selections!
    TitleThumbnailPair.where(variant_id: variants.select(:id))
                      .update_all(ab_selected: false, ab_winner: false, updated_at: Time.current)
  end

  def share_url(request = nil)
    if request
      "#{request.base_url}/p/#{share_token}"
    else
      "/p/#{share_token}"
    end
  end

  private

  def next_round_number
    (voting_rounds.maximum(:number) || 0) + 1
  end

  def concept_shuffle_seed(voter_name)
    Digest::SHA256.hexdigest("#{voter_name}-#{id}-concepts").to_i(16)
  end

  def generate_share_token
    self.share_token ||= SecureRandom.urlsafe_base64(8)
  end
end
