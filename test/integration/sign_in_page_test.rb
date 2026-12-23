require "test_helper"

class SignInPageTest < ActionDispatch::IntegrationTest
  test "sign-in page loads without a password reset link" do
    get new_user_session_path

    assert_response :success
    assert_select "a", text: "Forgot password?", count: 0
  end
end
