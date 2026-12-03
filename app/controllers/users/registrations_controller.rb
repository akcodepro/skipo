class Users::RegistrationsController < Devise::RegistrationsController
  before_action :protect_demo_account, only: [ :edit, :update, :destroy ]

  private

    def protect_demo_account
      if current_user.demo?
        redirect_to authenticated_root_path,
                    alert: "The demo account stays as it is. Sign up to make your own!"
      end
    end
end
