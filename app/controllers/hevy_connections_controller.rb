class HevyConnectionsController < ApplicationController
  before_action :block_demo_account

  AUTHORIZE_URL = "https://hevy.com/oauth/authorize"

  def connect
    # A random, single-use value. Hevy hands it back, and we check it's ours.
    state = SecureRandom.urlsafe_base64(32)
    session[:hevy_oauth_state] = state

    query = { client_id: ENV.fetch("HEVY_CLIENT_ID"), redirect_uri: hevy_callback_url, state: state }.to_query
    redirect_to "#{AUTHORIZE_URL}?#{query}", allow_other_host: true
  end

  def callback
    # delete, not read: a state can only be used once.
    expected_state = session.delete(:hevy_oauth_state)

    unless expected_state.present? && params[:state].present? &&
           ActiveSupport::SecurityUtils.secure_compare(expected_state, params[:state].to_s)
      return redirect_to workout_sessions_path, alert: "That Hevy link didn't work. Please try connecting again."
    end

    if params[:error].present?
      return redirect_to workout_sessions_path, notice: "Hevy wasn't connected."
    end

    tokens = HevyOauth.exchange_code(params[:code].to_s)
    connection = current_user.hevy_connection || current_user.build_hevy_connection
    connection.update!(
      hevy_user_id: tokens["user_id"].to_s,
      access_token: tokens["access_token"],
      refresh_token: tokens["refresh_token"],
      expires_at: tokens["expires_in"].to_i.seconds.from_now,
      username: tokens["username"]
    )

    redirect_to workout_sessions_path, notice: "Connected to Hevy as #{connection.username}."
  rescue ActiveRecord::RecordNotUnique
    redirect_to workout_sessions_path, alert: "This Hevy account is already linked to another SKIPO account."
  rescue HevyOauth::Error
    redirect_to workout_sessions_path, alert: "Couldn't connect to Hevy. Please try again."
  end

  def destroy
    current_user.hevy_connection&.destroy
    redirect_to workout_sessions_path, notice: "Disconnected from Hevy. You can also remove SKIPO in Hevy under Settings → Apps and AI plugins."
  end

  private

  def block_demo_account
    return unless current_user.demo?

    redirect_to workout_sessions_path, alert: "Hevy sync is unavailable for the demo account."
  end
end
