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
    state = start_connect

    assert_response :redirect
    assert response.location.start_with?("https://hevy.com/oauth/authorize?")

    uri = URI.parse(response.location)
    query = Rack::Utils.parse_query(uri.query)

    assert_equal ENV["HEVY_CLIENT_ID"], query["client_id"]
    assert_equal hevy_callback_url, query["redirect_uri"]
    assert state.present?
  end

  test "a callback with the wrong state doesn't connect" do
    start_connect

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

  test "declining on Hevy doesn't connect" do
    state = start_connect

    assert_no_difference "HevyConnection.count" do
      get hevy_callback_path,
          params: {
            state: state,
            error: "access_denied"
          }
    end

    assert_redirected_to workout_sessions_path
    assert_equal "Hevy wasn't connected.", flash[:notice]
  end

  test "a successful callback saves the connection" do
    state = start_connect

    fake_tokens = {
      "access_token" => "fake-access-token",
      "refresh_token" => "fake-refresh-token",
      "expires_in" => 3600,
      "user_id" => "fake-hevy-user-id",
      "username" => "alex_hevy"
    }

    assert_difference "HevyConnection.count", 1 do
      HevyOauth.stub(:exchange_code, fake_tokens) do
        get hevy_callback_path,
            params: {
              state: state,
              code: "fake-auth-code"
            }
      end
    end

    assert_redirected_to workout_sessions_path

    connection = @user.reload.hevy_connection

    assert_equal @user, connection.user
    assert_equal "alex_hevy", connection.username
    assert_equal "fake-access-token", connection.access_token

    assert_equal(
      "Connected to Hevy as alex_hevy.",
      flash[:notice]
    )
  end

  test "the demo account can't connect Hevy" do
    sign_out @user
    demo = create_user(name: "Jamie")
    demo.update!(demo: true)
    sign_in demo

    post hevy_connect_path

    assert_redirected_to workout_sessions_path
    assert_equal "Hevy sync is unavailable for the demo account.", flash[:alert]
  end

  test "connected user can disconnect Hevy" do
    HevyConnection.create!(
      user: @user,
      hevy_user_id: "12345",
      username: "testuser",
      access_token: "test_access_token",
      refresh_token: "test_refresh_token",
      expires_at: 1.hour.from_now
    )

    assert_difference("HevyConnection.count", -1) do
      delete hevy_disconnect_path
    end

    assert_redirected_to workout_sessions_path
    assert_equal(
      "Disconnected from Hevy. You can also remove SKIPO in Hevy under Settings → Apps and AI plugins.",
      flash[:notice]
    )
  end

  private

  def start_connect
    post hevy_connect_path

    uri = URI.parse(response.location)
    query = Rack::Utils.parse_query(uri.query)

    query.fetch("state")
  end
end
