module RoundRemovable
  extend ActiveSupport::Concern

  private

  def removal_target_round
    @video.current_round || @video.latest_round
  end

  def soft_remove_from_round?
    removal_target_round&.supports_soft_removal?
  end

  def soft_remove_record!(record)
    round = removal_target_round
    raise ActiveRecord::RecordNotFound, "No voting round" unless round

    round.exclude!(record)
    round
  end

  def restore_record!(record)
    round = removal_target_round
    raise ActiveRecord::RecordNotFound, "No voting round" unless round
    raise ActiveRecord::RecordNotFound, "Round does not support restore" unless round.supports_soft_removal?

    round.restore!(record)
    round
  end
end
