# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_12_18_153000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "yt_username", null: false
    t.string "yt_profile_picture_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "channel_banner_url"
    t.string "subscriber_count"
    t.index ["email"], name: "index_admin_users_on_email", unique: true
  end

  create_table "channel_videos", force: :cascade do |t|
    t.bigint "admin_user_id", null: false
    t.string "title", null: false
    t.string "thumbnail_url"
    t.string "view_count", default: "1.2K views", null: false
    t.string "published_at_label", default: "1 day ago", null: false
    t.string "duration"
    t.string "youtube_url"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "position"], name: "index_channel_videos_on_admin_user_id_and_position"
    t.index ["admin_user_id"], name: "index_channel_videos_on_admin_user_id"
  end

  create_table "concept_pairs", force: :cascade do |t|
    t.bigint "concept_id", null: false
    t.string "title", null: false
    t.string "thumbnail_url"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["concept_id"], name: "index_concept_pairs_on_concept_id"
  end

  create_table "concept_votes", force: :cascade do |t|
    t.bigint "concept_id", null: false
    t.string "voter_name", null: false
    t.integer "interest_score", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "concept_thoughts"
    t.text "improvement_suggestions"
    t.index ["concept_id", "voter_name"], name: "index_concept_votes_on_concept_id_and_voter_name", unique: true
    t.index ["concept_id"], name: "index_concept_votes_on_concept_id"
  end

  create_table "concepts", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.boolean "picked", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["video_id"], name: "index_concepts_on_video_id"
  end

  create_table "pair_votes", force: :cascade do |t|
    t.bigint "variant_id", null: false
    t.bigint "title_thumbnail_pair_id", null: false
    t.string "voter_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "voting_round_id", null: false
    t.index ["title_thumbnail_pair_id"], name: "index_pair_votes_on_title_thumbnail_pair_id"
    t.index ["variant_id"], name: "index_pair_votes_on_variant_id"
    t.index ["voting_round_id", "variant_id", "voter_name"], name: "index_pair_votes_on_round_variant_voter", unique: true
    t.index ["voting_round_id"], name: "index_pair_votes_on_voting_round_id"
  end

  create_table "round_exclusions", force: :cascade do |t|
    t.bigint "voting_round_id", null: false
    t.string "excludable_type", null: false
    t.bigint "excludable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["voting_round_id", "excludable_type", "excludable_id"], name: "index_round_exclusions_uniqueness", unique: true
    t.index ["voting_round_id"], name: "index_round_exclusions_on_voting_round_id"
  end

  create_table "recipients", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "admin_user_id", null: false
    t.string "share_url"
    t.index ["admin_user_id", "name"], name: "index_recipients_on_admin_user_id_and_name", unique: true
    t.index ["admin_user_id"], name: "index_recipients_on_admin_user_id"
  end

  create_table "title_thumbnail_pairs", force: :cascade do |t|
    t.bigint "variant_id", null: false
    t.string "title", null: false
    t.string "thumbnail_url"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "ab_selected", default: false, null: false
    t.boolean "ab_winner", default: false, null: false
    t.index ["variant_id"], name: "index_title_thumbnail_pairs_on_variant_id"
  end

  create_table "top_picks", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.bigint "title_thumbnail_pair_id", null: false
    t.string "voter_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "voting_round_id", null: false
    t.index ["title_thumbnail_pair_id"], name: "index_top_picks_on_title_thumbnail_pair_id"
    t.index ["video_id"], name: "index_top_picks_on_video_id"
    t.index ["voting_round_id", "title_thumbnail_pair_id", "voter_name"], name: "index_top_picks_on_round_pair_voter", unique: true
    t.index ["voting_round_id", "voter_name"], name: "index_top_picks_on_round_and_voter"
    t.index ["voting_round_id"], name: "index_top_picks_on_voting_round_id"
  end

  create_table "variant_votes", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.bigint "variant_id", null: false
    t.string "voter_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "voting_round_id", null: false
    t.index ["variant_id"], name: "index_variant_votes_on_variant_id"
    t.index ["video_id"], name: "index_variant_votes_on_video_id"
    t.index ["voting_round_id", "variant_id", "voter_name"], name: "index_variant_votes_on_round_variant_voter", unique: true
    t.index ["voting_round_id", "voter_name", "position"], name: "index_variant_votes_on_round_voter_position", unique: true
    t.index ["voting_round_id"], name: "index_variant_votes_on_voting_round_id"
  end

  create_table "variants", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["video_id"], name: "index_variants_on_video_id"
  end

  create_table "video_shares", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.bigint "recipient_id", null: false
    t.string "token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["recipient_id"], name: "index_video_shares_on_recipient_id"
    t.index ["token"], name: "index_video_shares_on_token", unique: true
    t.index ["video_id", "recipient_id"], name: "index_video_shares_on_video_id_and_recipient_id", unique: true
    t.index ["video_id"], name: "index_video_shares_on_video_id"
  end

  create_table "videos", force: :cascade do |t|
    t.bigint "admin_user_id", null: false
    t.string "working_title", null: false
    t.string "sample_views", default: "1.2K views"
    t.string "share_token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "video_duration", default: "10:30"
    t.string "youtube_url"
    t.text "share_message"
    t.string "status", default: "voting", null: false
    t.index ["admin_user_id"], name: "index_videos_on_admin_user_id"
    t.index ["share_token"], name: "index_videos_on_share_token", unique: true
  end

  create_table "vote_feedbacks", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.string "voter_name", null: false
    t.integer "interest_score", null: false
    t.text "comments"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["video_id", "voter_name"], name: "index_vote_feedbacks_on_video_id_and_voter_name", unique: true
    t.index ["video_id"], name: "index_vote_feedbacks_on_video_id"
  end

  create_table "voting_rounds", force: :cascade do |t|
    t.bigint "video_id", null: false
    t.integer "number", null: false
    t.string "status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["video_id", "number"], name: "index_voting_rounds_on_video_id_and_number", unique: true
    t.index ["video_id"], name: "index_voting_rounds_on_video_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "channel_videos", "admin_users"
  add_foreign_key "concept_pairs", "concepts"
  add_foreign_key "concept_votes", "concepts"
  add_foreign_key "concepts", "videos"
  add_foreign_key "pair_votes", "title_thumbnail_pairs"
  add_foreign_key "pair_votes", "variants"
  add_foreign_key "pair_votes", "voting_rounds"
  add_foreign_key "recipients", "admin_users"
  add_foreign_key "round_exclusions", "voting_rounds"
  add_foreign_key "title_thumbnail_pairs", "variants"
  add_foreign_key "top_picks", "title_thumbnail_pairs"
  add_foreign_key "top_picks", "videos"
  add_foreign_key "top_picks", "voting_rounds"
  add_foreign_key "variant_votes", "variants"
  add_foreign_key "variant_votes", "videos"
  add_foreign_key "variant_votes", "voting_rounds"
  add_foreign_key "variants", "videos"
  add_foreign_key "video_shares", "recipients"
  add_foreign_key "video_shares", "videos"
  add_foreign_key "videos", "admin_users"
  add_foreign_key "vote_feedbacks", "videos"
  add_foreign_key "voting_rounds", "videos"
end
