require "test_helper"

class Admin::PairsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = AdminUser.create!(
      email: "admin-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      yt_username: "TestChannel"
    )
    post admin_login_path, params: { email: @admin.email, password: "password123" }
    @video = @admin.videos.create!(working_title: "Test Video")
    @variant = @video.variants.create!(name: "Variant A", position: 0)
    @pair = @variant.title_thumbnail_pairs.create!(
      title: "Pair A",
      thumbnail_url: "https://example.com/thumb.jpg",
      position: 0
    )
  end

  test "destroy permanently deletes a pair in round 1" do
    assert_difference("TitleThumbnailPair.count", -1) do
      delete admin_video_variant_pair_path(@video, @variant, @pair)
    end

    assert_redirected_to admin_video_path(@video)
    assert_nil TitleThumbnailPair.find_by(id: @pair.id)
  end

  test "destroy excludes a pair from later rounds instead of deleting" do
    @video.start_new_round!

    assert_no_difference("TitleThumbnailPair.count") do
      assert_difference("RoundExclusion.count", 1) do
        delete admin_video_variant_pair_path(@video, @variant, @pair)
      end
    end

    assert_redirected_to admin_video_path(@video)
    assert @pair.reload.persisted?
    assert @video.current_round.excluded?(@pair)
  end

  test "restore brings a soft-removed pair back into the round" do
    @video.start_new_round!
    @video.current_round.exclude!(@pair)

    patch restore_admin_video_variant_pair_path(@video, @variant, @pair)

    assert_redirected_to admin_video_path(@video)
    assert_not @video.current_round.excluded?(@pair)
  end
end
