class CreateRoundExclusions < ActiveRecord::Migration[7.2]
  def change
    create_table :round_exclusions do |t|
      t.references :voting_round, null: false, foreign_key: true
      t.string :excludable_type, null: false
      t.bigint :excludable_id, null: false

      t.timestamps
    end

    add_index :round_exclusions,
              [ :voting_round_id, :excludable_type, :excludable_id ],
              unique: true,
              name: "index_round_exclusions_uniqueness"
  end
end
