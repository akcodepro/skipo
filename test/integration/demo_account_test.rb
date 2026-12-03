require "test_helper"

class DemoAccountTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @demo = create_user(name: "Jamie")
    @demo.update!(demo: true)
  end

  test "the demo user can't open the account page" do
    sign_in @demo

    get edit_user_registration_path

    assert_redirected_to authenticated_root_path
  end

  test "the demo user can't change the email" do
    sign_in @demo

    patch user_registration_path,
      params: { user: { email: "new@example.com", current_password: "password123" } }

    assert_redirected_to authenticated_root_path
    assert_not_equal "new@example.com", @demo.reload.email
  end

  test "the demo user can't delete the account" do
    sign_in @demo

    assert_no_difference "User.count" do
      delete user_registration_path
    end
  end

  test "a demo share keeps the caption but drops the photo" do
    sign_in @demo
    workout_session = create_finished_session(user: @demo)

    post workout_session_shared_workout_path(workout_session),
      params: { shared_workout: { caption: "Demo jump", photo: fixture_file_upload("photo.jpg", "image/jpeg") } }

    shared_workout = @demo.shared_workouts.last
    assert_equal "Demo jump", shared_workout.caption
    assert_not shared_workout.photo.attached?
  end

  test "a normal user can still open the account page" do
    sign_in create_user

    get edit_user_registration_path

    assert_response :success
  end
end
