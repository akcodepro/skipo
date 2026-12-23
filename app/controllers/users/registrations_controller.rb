class Users::RegistrationsController < Devise::RegistrationsController
  rate_limit  to: 5,
              within: 1.hour,
              only: :create,
              name: "registration-per-ip",
              by: -> { request.remote_ip },
              with: -> {
                redirect_to new_user_registration_path,
                alert: "Too many sign-up attempts. Please try again later."
              }

  before_action :protect_demo_account, only: [ :edit, :update, :destroy ]

  private

    def protect_demo_account
      if current_user.demo?
        redirect_to authenticated_root_path,
                    alert: "The demo account stays as it is. Sign up to make your own!"
      end
    end
end
