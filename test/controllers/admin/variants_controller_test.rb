require "test_helper"

class Admin::VariantsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = AdminUser.create!(
      email: "admin-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      yt_username: "TestChannel"
    )
    post admin_login_path, params: { email: @admin.email, password: "password123" }
    @video = @admin.videos.create!(working_title: "Test Video")
    @variant = @video.variants.create!(name: "Variant A", position: 0)
  end

  test "destroy permanently deletes a variant in round 1" do
    assert_difference("Variant.count", -1) do
      delete admin_video_variant_path(@video, @variant)
    end

    assert_redirected_to admin_video_path(@video)
    assert_nil Variant.find_by(id: @variant.id)
  end

  test "destroy excludes a variant from later rounds instead of deleting" do
    @video.start_new_round!

    assert_no_difference("Variant.count") do
      assert_difference("RoundExclusion.count", 1) do
        delete admin_video_variant_path(@video, @variant)
      end
    end

    assert_redirected_to admin_video_path(@video)
    assert @variant.reload.persisted?
    assert @video.current_round.excluded?(@variant)
  end

  test "restore brings a soft-removed variant back into the round" do
    @video.start_new_round!
    @video.current_round.exclude!(@variant)

    patch restore_admin_video_variant_path(@video, @variant)

    assert_redirected_to admin_video_path(@video)
    assert_not @video.current_round.excluded?(@variant)
  end
end
