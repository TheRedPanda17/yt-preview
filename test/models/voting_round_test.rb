require "test_helper"

class VotingRoundTest < ActiveSupport::TestCase
  setup do
    @admin = AdminUser.create!(
      email: "admin-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      yt_username: "TestChannel"
    )
    @video = @admin.videos.create!(working_title: "Test Video")
    @round1 = @video.latest_round
    @variant = @video.variants.create!(name: "Variant A", position: 0)
    @pair = @variant.title_thumbnail_pairs.create!(
      title: "Pair A",
      thumbnail_url: "https://example.com/thumb.jpg",
      position: 0
    )
  end

  test "round 1 does not support soft removal" do
    assert_equal 1, @round1.number
    assert_not @round1.supports_soft_removal?
  end

  test "later rounds support soft removal" do
    @video.start_new_round!
    round2 = @video.current_round

    assert_equal 2, round2.number
    assert round2.supports_soft_removal?
  end

  test "exclude! keeps the record and clears current-round votes" do
    @video.start_new_round!
    round2 = @video.current_round

    round2.variant_votes.create!(
      video: @video,
      variant: @variant,
      voter_name: "Alex",
      position: 1
    )
    round2.pair_votes.create!(
      variant: @variant,
      title_thumbnail_pair: @pair,
      voter_name: "Alex"
    )
    round2.top_picks.create!(
      video: @video,
      title_thumbnail_pair: @pair,
      voter_name: "Alex",
      position: 1
    )

    round2.exclude!(@variant)

    assert @variant.reload.persisted?
    assert @pair.reload.persisted?
    assert round2.excluded?(@variant)
    assert_equal 0, round2.variant_votes.count
    assert_equal 0, round2.pair_votes.count
    assert_equal 0, round2.top_picks.count
    assert_not_includes @video.variants_for_round(round2).map(&:id), @variant.id
  end

  test "exclude! on a pair preserves prior round votes" do
    @round1.pair_votes.create!(
      variant: @variant,
      title_thumbnail_pair: @pair,
      voter_name: "Alex"
    )

    @video.start_new_round!
    round2 = @video.current_round
    round2.pair_votes.create!(
      variant: @variant,
      title_thumbnail_pair: @pair,
      voter_name: "Blake"
    )

    round2.exclude!(@pair)

    assert @pair.reload.persisted?
    assert_equal 1, @round1.pair_votes.count
    assert_equal 0, round2.pair_votes.count
    assert_empty @video.pairs_for_variant_in_round(@variant, round2)
  end

  test "restore! brings a record back into the round" do
    @video.start_new_round!
    round2 = @video.current_round
    round2.exclude!(@pair)

    round2.restore!(@pair)

    assert_not round2.excluded?(@pair)
    assert_includes @video.pairs_for_variant_in_round(@variant, round2).map(&:id), @pair.id
  end

  test "new rounds start without prior exclusions" do
    @video.start_new_round!
    round2 = @video.current_round
    round2.exclude!(@variant)

    @video.start_new_round!
    round3 = @video.current_round

    assert_not round3.excluded?(@variant)
    assert_includes @video.variants_for_round(round3).map(&:id), @variant.id
  end
end
