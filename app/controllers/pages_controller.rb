class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :home, :stage ]

  def home
  end

  def stage
    render layout: "stage"
  end
end
