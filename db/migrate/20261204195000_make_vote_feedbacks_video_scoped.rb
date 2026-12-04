class MakeVoteFeedbacksVideoScoped < ActiveRecord::Migration[7.2]
  # Cleanup for environments that ran an earlier version of CreateVotingRounds
  # which temporarily attached vote_feedbacks to rounds. Fresh installs skip this.
  def up
    return unless column_exists?(:vote_feedbacks, :voting_round_id)

    say_with_time "dedupe vote_feedbacks per video/voter" do
      execute <<~SQL.squish
        DELETE FROM vote_feedbacks
        WHERE id IN (
          SELECT id FROM (
            SELECT id,
                   ROW_NUMBER() OVER (
                     PARTITION BY video_id, voter_name
                     ORDER BY updated_at DESC, id DESC
                   ) AS rn
            FROM vote_feedbacks
          ) ranked
          WHERE rn > 1
        )
      SQL
    end

    if index_exists?(:vote_feedbacks, [ :voting_round_id, :voter_name ], name: "index_vote_feedbacks_on_round_and_voter")
      remove_index :vote_feedbacks, name: "index_vote_feedbacks_on_round_and_voter"
    end

    remove_reference :vote_feedbacks, :voting_round, foreign_key: true

    unless index_exists?(:vote_feedbacks, [ :video_id, :voter_name ], name: "index_vote_feedbacks_on_video_id_and_voter_name")
      add_index :vote_feedbacks, [ :video_id, :voter_name ],
                unique: true, name: "index_vote_feedbacks_on_video_id_and_voter_name"
    end
  end

  def down
    # Irreversible cleanup; feedback remains video-scoped.
  end
end
