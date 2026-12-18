class VotesController < ApplicationController
  before_action :set_video
  before_action :set_video_share
  before_action :require_voter
  before_action :require_active_voting_round, only: [ :vote_variant, :vote_pair, :vote_top_picks, :submit_feedback ]

  def vote_concept
    unless @video.concept_planning?
      return redirect_to preview_path(@video.share_token, @video_share.token), alert: "Concept planning is not active."
    end

    concept = @video.concepts.find(params[:concept_id])
    interest_score = params[:interest_score].to_i

    unless (1..10).cover?(interest_score)
      return redirect_to_concept_step(ci: params[:ci], alert: "Please pick an interest level.")
    end

    vote = concept.concept_votes.find_or_initialize_by(voter_name: voter_name)
    vote.interest_score = interest_score
    vote.concept_thoughts = params[:concept_thoughts]
    vote.improvement_suggestions = params[:improvement_suggestions]

    unless vote.save
      return redirect_to_concept_step(ci: params[:ci], alert: "Please answer both feedback questions and pick an interest level.")
    end

    current_ci = (params[:ci] || "0").to_i
    shuffled = @video.shuffled_concepts_for(voter_name)
    next_ci = current_ci + 1

    if next_ci < shuffled.size
      redirect_to_concept_step(ci: next_ci, notice: "Rating saved!")
    else
      redirect_to preview_path(@video.share_token, @video_share.token, step: "concept_done"), notice: "All concepts rated!"
    end
  end

  def vote_variant
    variants = @video.variants_for_round(@voting_round)
    variant_ids = Array(params[:variant_ids]).map(&:to_i).uniq
    total_variants = variants.size

    if variant_ids.size != total_variants
      return redirect_to_step("1", alert: "Please rank all #{total_variants} variants.")
    end

    valid_ids = variants.map(&:id)
    unless (variant_ids - valid_ids).empty?
      return redirect_to_step("1", alert: "Invalid selection.")
    end

    ActiveRecord::Base.transaction do
      @voting_round.variant_votes.where(voter_name: voter_name).delete_all
      variant_ids.each_with_index do |vid, idx|
        @voting_round.variant_votes.create!(
          video: @video,
          voter_name: voter_name,
          variant_id: vid,
          position: idx + 1
        )
      end
    end

    # Go to step 2 (first variant)
    redirect_to_step("2", vi: 0, notice: "Variant rankings saved!")
  end

  def vote_pair
    variants = @video.variants_for_round(@voting_round)
    variant = variants.detect { |v| v.id == params[:variant_id].to_i }
    unless variant
      return redirect_to_step("2", vi: params[:vi], alert: "That variant is not in this round.")
    end

    pair = @video.pairs_for_variant_in_round(variant, @voting_round)
                 .detect { |p| p.id == params[:pair_id].to_i }
    unless pair
      return redirect_to_step("2", vi: params[:vi], alert: "That pair is not in this round.")
    end

    vote = @voting_round.pair_votes.find_or_initialize_by(variant_id: variant.id, voter_name: voter_name)
    vote.title_thumbnail_pair = pair

    unless vote.save
      return redirect_to_step("2", vi: params[:vi], alert: "Could not record vote.")
    end

    # Move to next variant or step 3
    current_vi = (params[:vi] || "0").to_i
    next_vi = current_vi + 1
    if next_vi < variants.size
      redirect_to_step("2", vi: next_vi, notice: "Vote recorded!")
    else
      redirect_to_step("3", notice: "All pair votes recorded!")
    end
  end

  def vote_top_picks
    pair_ids = Array(params[:pair_ids]).map(&:to_i).uniq.first(3)

    if pair_ids.size != 3
      return redirect_to_step("3", alert: "Please pick exactly 3 favorites.")
    end

    all_pair_ids = @video.variants_for_round(@voting_round).flat_map do |variant|
      @video.pairs_for_variant_in_round(variant, @voting_round).map(&:id)
    end
    unless (pair_ids - all_pair_ids).empty?
      return redirect_to_step("3", alert: "Invalid selection.")
    end

    ActiveRecord::Base.transaction do
      @voting_round.top_picks.where(voter_name: voter_name).delete_all
      pair_ids.each_with_index do |pair_id, idx|
        @voting_round.top_picks.create!(
          video: @video,
          voter_name: voter_name,
          title_thumbnail_pair_id: pair_id,
          position: idx + 1
        )
      end
    end

    redirect_to_step("4", notice: "Top 3 picks saved!")
  end

  def submit_feedback
    feedback = @video.vote_feedbacks.find_or_initialize_by(voter_name: voter_name)
    feedback.interest_score = params[:interest_score]
    feedback.comments = params[:comments]

    if feedback.save
      redirect_to_step("done", notice: "Thanks for your feedback!")
    else
      redirect_to_step("4", alert: "Could not save feedback. Please pick an interest level.")
    end
  end

  private

  def redirect_to_step(step, vi: nil, **flash_opts)
    params_hash = { step: step }
    params_hash[:vi] = vi if vi
    redirect_to preview_path(@video.share_token, @video_share.token, params_hash), flash_opts
  end

  def redirect_to_concept_step(ci: nil, **flash_opts)
    params_hash = { step: "concept" }
    params_hash[:ci] = ci if ci
    redirect_to preview_path(@video.share_token, @video_share.token, params_hash), flash_opts
  end

  def set_video
    @video = Video.find_by!(share_token: params[:share_token])
  end

  def set_video_share
    @video_share = @video.video_shares.find_by!(token: params[:recipient_token])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Invalid voting link."
  end

  def require_voter
    unless voter_name.present?
      redirect_to_step("1", alert: "Please enter your name first.")
    end
  end

  def require_active_voting_round
    unless @video.voting?
      return redirect_to preview_path(@video.share_token, @video_share.token), alert: "Voting is not active."
    end

    @voting_round = @video.current_round
    unless @voting_round&.open?
      redirect_to preview_path(@video.share_token, @video_share.token), alert: "Voting is not active."
    end
  end
end
