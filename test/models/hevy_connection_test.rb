require "test_helper"

class HevyConnectionTest < ActiveSupport::TestCase
  setup do
    @user = create_user
  end

  test "tokens are encrypted in the database" do
    connection = HevyConnection.create!(
      user: @user,
      hevy_user_id: "hevy-123",
      access_token: "plain-access",
      refresh_token: "plain-refresh",
      expires_at: 1.hour.from_now
    )

    connection.reload

    assert_equal "plain-access", connection.access_token
    assert_equal "plain-refresh", connection.refresh_token

    assert_not_equal "plain-access", connection.ciphertext_for(:access_token)
    assert_not_equal "plain-refresh", connection.ciphertext_for(:refresh_token)
  end

  test "a user can only have one Hevy connection" do
    HevyConnection.create!(
      user: @user,
      hevy_user_id: "hevy-123",
      access_token: "access-1",
      refresh_token: "refresh-1",
      expires_at: 1.hour.from_now
    )

    assert_raises(ActiveRecord::RecordNotUnique) do
      HevyConnection.create!(
        user: @user,
        hevy_user_id: "hevy-456",
        access_token: "access-2",
        refresh_token: "refresh-2",
        expires_at: 1.hour.from_now
      )
    end
  end

  test "a Hevy account can only be linked to one SKIPO user" do
    another_user = create_user(name: "Sam")

    HevyConnection.create!(
      user: @user,
      hevy_user_id: "hevy-123",
      access_token: "access-1",
      refresh_token: "refresh-1",
      expires_at: 1.hour.from_now
    )

    assert_raises(ActiveRecord::RecordNotUnique) do
      HevyConnection.create!(
        user: another_user,
        hevy_user_id: "hevy-123",
        access_token: "access-2",
        refresh_token: "refresh-2",
        expires_at: 1.hour.from_now
      )
    end
  end
end
