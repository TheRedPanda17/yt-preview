class CreateVotingRounds < ActiveRecord::Migration[7.2]
  def up
    create_table :voting_rounds do |t|
      t.references :video, null: false, foreign_key: true
      t.integer :number, null: false
      t.string :status, null: false, default: "open"
      t.timestamps
    end

    add_index :voting_rounds, [ :video_id, :number ], unique: true

    add_reference :variant_votes, :voting_round, foreign_key: true
    add_reference :pair_votes, :voting_round, foreign_key: true
    add_reference :top_picks, :voting_round, foreign_key: true
    add_reference :vote_feedbacks, :voting_round, foreign_key: true

    # Backfill: one round per video, attach existing votes
    say_with_time "backfill voting rounds" do
      execute <<~SQL.squish
        INSERT INTO voting_rounds (video_id, number, status, created_at, updated_at)
        SELECT id,
               1,
               CASE WHEN status = 'ended' THEN 'closed' ELSE 'open' END,
               NOW(),
               NOW()
        FROM videos
      SQL

      execute <<~SQL.squish
        UPDATE variant_votes
        SET voting_round_id = voting_rounds.id
        FROM voting_rounds
        WHERE voting_rounds.video_id = variant_votes.video_id
          AND voting_rounds.number = 1
      SQL

      execute <<~SQL.squish
        UPDATE pair_votes
        SET voting_round_id = voting_rounds.id
        FROM variants
        INNER JOIN voting_rounds
          ON voting_rounds.video_id = variants.video_id
         AND voting_rounds.number = 1
        WHERE variants.id = pair_votes.variant_id
      SQL

      execute <<~SQL.squish
        UPDATE top_picks
        SET voting_round_id = voting_rounds.id
        FROM voting_rounds
        WHERE voting_rounds.video_id = top_picks.video_id
          AND voting_rounds.number = 1
      SQL

      execute <<~SQL.squish
        UPDATE vote_feedbacks
        SET voting_round_id = voting_rounds.id
        FROM voting_rounds
        WHERE voting_rounds.video_id = vote_feedbacks.video_id
          AND voting_rounds.number = 1
      SQL
    end

    change_column_null :variant_votes, :voting_round_id, false
    change_column_null :pair_votes, :voting_round_id, false
    change_column_null :top_picks, :voting_round_id, false
    change_column_null :vote_feedbacks, :voting_round_id, false

    # Replace uniqueness indexes to include voting_round_id
    remove_index :variant_votes, name: "index_variant_votes_on_video_variant_voter"
    remove_index :variant_votes, name: "index_variant_votes_on_video_voter_position"
    add_index :variant_votes, [ :voting_round_id, :variant_id, :voter_name ],
              unique: true, name: "index_variant_votes_on_round_variant_voter"
    add_index :variant_votes, [ :voting_round_id, :voter_name, :position ],
              unique: true, name: "index_variant_votes_on_round_voter_position"

    remove_index :pair_votes, name: "index_pair_votes_on_variant_id_and_voter_name"
    add_index :pair_votes, [ :voting_round_id, :variant_id, :voter_name ],
              unique: true, name: "index_pair_votes_on_round_variant_voter"

    remove_index :top_picks, name: "index_top_picks_uniqueness"
    remove_index :top_picks, name: "index_top_picks_on_video_and_voter"
    add_index :top_picks, [ :voting_round_id, :title_thumbnail_pair_id, :voter_name ],
              unique: true, name: "index_top_picks_on_round_pair_voter"
    add_index :top_picks, [ :voting_round_id, :voter_name ],
              name: "index_top_picks_on_round_and_voter"

    remove_index :vote_feedbacks, name: "index_vote_feedbacks_on_video_id_and_voter_name"
    add_index :vote_feedbacks, [ :voting_round_id, :voter_name ],
              unique: true, name: "index_vote_feedbacks_on_round_and_voter"
  end

  def down
    remove_index :vote_feedbacks, name: "index_vote_feedbacks_on_round_and_voter"
    add_index :vote_feedbacks, [ :video_id, :voter_name ], unique: true,
              name: "index_vote_feedbacks_on_video_id_and_voter_name"

    remove_index :top_picks, name: "index_top_picks_on_round_pair_voter"
    remove_index :top_picks, name: "index_top_picks_on_round_and_voter"
    add_index :top_picks, [ :video_id, :title_thumbnail_pair_id, :voter_name ],
              unique: true, name: "index_top_picks_uniqueness"
    add_index :top_picks, [ :video_id, :voter_name ], name: "index_top_picks_on_video_and_voter"

    remove_index :pair_votes, name: "index_pair_votes_on_round_variant_voter"
    add_index :pair_votes, [ :variant_id, :voter_name ], unique: true,
              name: "index_pair_votes_on_variant_id_and_voter_name"

    remove_index :variant_votes, name: "index_variant_votes_on_round_variant_voter"
    remove_index :variant_votes, name: "index_variant_votes_on_round_voter_position"
    add_index :variant_votes, [ :video_id, :variant_id, :voter_name ], unique: true,
              name: "index_variant_votes_on_video_variant_voter"
    add_index :variant_votes, [ :video_id, :voter_name, :position ], unique: true,
              name: "index_variant_votes_on_video_voter_position"

    remove_reference :vote_feedbacks, :voting_round, foreign_key: true
    remove_reference :top_picks, :voting_round, foreign_key: true
    remove_reference :pair_votes, :voting_round, foreign_key: true
    remove_reference :variant_votes, :voting_round, foreign_key: true

    drop_table :voting_rounds
  end
end
