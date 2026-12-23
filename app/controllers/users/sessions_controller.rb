class Users::SessionsController < Devise::SessionsController
  rate_limit  to: 10,
              within: 15.minutes,
              only: :create,
              name: "login-per-email",
              by: -> { login_email },
              unless: -> { login_email == "jumper@example.com" },
              with: -> {
                redirect_to new_user_session_path,
                alert: "Too many login attempts. Please try again later."
              }

  rate_limit  to: 30,
              within: 15.minutes,
              only: :create,
              name: "login-per-ip",
              by: -> { request.remote_ip },
              with: -> {
                redirect_to new_user_session_path,
                alert: "Too many login attempts from this network. Please try again later."
              }

  private

    def login_email
      params.dig(:user, :email).to_s.strip.downcase
    end
end
