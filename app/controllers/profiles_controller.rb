class ProfilesController < ApplicationController
  layout "preview"

  def show
    unless voter_name
      redirect_to root_path, alert: "No voter profile found."
      return
    end

    # Find all recipients matching this voter name (could span multiple admins)
    recipient_ids = Recipient.where(name: voter_name).pluck(:id)

    # Get all video shares for these recipients, with eager-loaded associations
    @video_shares = VideoShare
      .where(recipient_id: recipient_ids)
      .includes(video: [ :admin_user, :voting_rounds, { variants: { title_thumbnail_pairs: { thumbnail_attachment: :blob } } } ], recipient: [])
      .order(created_at: :desc)

    videos = @video_shares.map(&:video)
    round_ids = videos.filter_map { |video| (video.ended? ? video.latest_round : video.current_round)&.id }

    voted_round_ids = if round_ids.any?
      VariantVote.where(voter_name: voter_name, voting_round_id: round_ids).distinct.pluck(:voting_round_id)
    else
      []
    end
    top_pick_round_ids = if round_ids.any?
      TopPick.where(voter_name: voter_name, voting_round_id: round_ids).distinct.pluck(:voting_round_id)
    else
      []
    end
    feedback_video_ids = VoteFeedback.where(voter_name: voter_name, video_id: videos.map(&:id)).pluck(:video_id)

    @voting_progress = {}
    concept_vote_video_ids = ConceptVote.joins(:concept).where(concepts: { video_id: videos.map(&:id) }, voter_name: voter_name).pluck("concepts.video_id").uniq

    @video_shares.each do |vs|
      video = vs.video
      round = video.ended? ? video.latest_round : video.current_round
      has_concept_votes = concept_vote_video_ids.include?(video.id)
      has_votes = round && voted_round_ids.include?(round.id)
      has_round_top_picks = round && top_pick_round_ids.include?(round.id)
      has_feedback = feedback_video_ids.include?(video.id)

      @voting_progress[video.id] =
        if video.concept_planning?
          has_concept_votes ? :completed : :not_started
        elsif has_round_top_picks && has_feedback
          :completed
        elsif has_votes
          :in_progress
        else
          :not_started
        end
    end
  end
end
