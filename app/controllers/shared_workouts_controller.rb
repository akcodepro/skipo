class SharedWorkoutsController < ApplicationController
  rate_limit to: 5, within: 1.hour,
             by: -> { current_user.demo? ? request.remote_ip : current_user.id },
             only: :create,
             with: -> {
               redirect_back(
                 fallback_location: shared_workouts_path,
                 alert: "Easy, tiger! You've reached the sharing limit. Please try again later."
               )
             }

  before_action :set_workout_session, only: %i[ create ]
  before_action :set_shared_workout, only: %i[ update ]

  def index
    @shared_workouts = SharedWorkout
      .visible
      .includes(
        :likes,
        photo_attachment: :blob,
        workout_session: {
          workout: {
            workout_exercises: :exercise
          }
        },
        user: { profile_photo_attachment: :blob }
      )
      .order(created_at: :desc)
  end

  def create
    attributes = shared_workout_params
    attributes = attributes.except(:photo) if current_user.demo?

    @shared_workout = SharedWorkout.new(attributes.merge(user: current_user, workout_session: @workout_session))

    if @shared_workout.save
      redirect_to shared_workouts_path, notice: "Shared to the feed."
    else
      redirect_to workout_session_path(@workout_session), alert: @shared_workout.errors.full_messages.first
    end
  end

  def update
    hidden = visibility_params[:hidden] == "true"
    menu = params[:menu] == "true"

    if @shared_workout.update(hidden_at: hidden ? Time.current : nil)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace(
              helpers.dom_id(@shared_workout, :visibility),
              partial: "shared_workouts/post_visibility",
              locals: { shared_workout: @shared_workout, menu: menu }
            ),
            turbo_stream.replace(
              helpers.dom_id(@shared_workout),
              partial: hidden ? "shared_workouts/hidden_notice" : "shared_workouts/shared_workout",
              locals: { shared_workout: @shared_workout }
            )
          ]
        end

        format.html do
          redirect_back fallback_location: shared_workouts_path,
                        notice: hidden ? "Hidden from the feed." : "Back on the feed."
        end
      end
    else
      redirect_back fallback_location: shared_workouts_path,
                    alert: @shared_workout.errors.full_messages.first
    end
  end

  private
    def set_workout_session
      @workout_session = current_user.workout_sessions.completed.find(params[:workout_session_id])
    end

    def shared_workout_params
      params.expect(shared_workout: [ :caption, :photo ])
    end

    def visibility_params
      params.expect(shared_workout: [ :hidden ])
    end

    def set_shared_workout
      @shared_workout = current_user.shared_workouts.find(params[:id])
    end
end
