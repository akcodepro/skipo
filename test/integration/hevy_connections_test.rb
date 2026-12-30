require "test_helper"

class HevyConnectionsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    # CI has no .env, so give the controller a fake client ID.
    ENV["HEVY_CLIENT_ID"] ||= "test-client-id"
    @user = create_user
    sign_in @user
  end

  test "connect sends the user to Hevy with a state" do
    post hevy_connect_path

    assert_response :redirect
    assert response.location.start_with?("https://hevy.com/oauth/authorize?")

    uri = URI.parse(response.location)
    query = Rack::Utils.parse_query(uri.query)

    assert_equal ENV["HEVY_CLIENT_ID"], query["client_id"]
    assert_equal hevy_callback_url, query["redirect_uri"]
    assert query["state"].present?
  end

  test "a callback with the wrong state doesn't connect" do
    # Establish a legitimate state in the session.
    post hevy_connect_path

    assert_no_difference "HevyConnection.count" do
      get hevy_callback_path,
          params: {
            state: "made-up-state",
            code: "fake-auth-code"
          }
    end

    assert_redirected_to workout_sessions_path

    assert_equal(
      "That Hevy link didn't work. Please try connecting again.",
      flash[:alert]
    )
  end
end
