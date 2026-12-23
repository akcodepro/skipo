class WorkoutsController < ApplicationController
  rate_limit  to: 10, within: 24.hours,
              only: :create,
              name: "generation-per-user",
              by: -> { current_user.demo? ? request.remote_ip : current_user.id },
              with: -> {
                redirect_back(
                  fallback_location: new_workout_path,
                  alert: "Easy, tiger! You've reached today's generation limit. Please try again tomorrow."
                )
              }

  rate_limit  to: 250,
              within: 24.hours,
              only: :create,
              name: "generation-global",
              by: -> { "everyone" },
              with: -> {
                redirect_back(
                  fallback_location: new_workout_path,
                  alert: "SKIPO's coach needs a breather. Please try again tomorrow."
                )
              }

  CHOICE_FIELDS = %i[ difficulty requested_duration_seconds focus ].freeze
  def new
    @workout = Workout.new(difficulty: 2)
    @resumable_session = current_user.workout_sessions.resumable.order(started_at: :desc).first
    @display_name = current_user.display_name.upcase_first
  end

  def create
    choices = workout_params
    difficulty = choices[:difficulty].to_i
    focus = choices[:focus].compact_blank.presence || [ "fundamentals" ]
    requested_duration_seconds = choices[:requested_duration_seconds].to_i

    unless valid_choices?(difficulty: difficulty, focus: focus, requested_duration_seconds: requested_duration_seconds)
      return redirect_to new_workout_path, alert: "Those choices didn't look right. Have another go?"
    end

    GenerationStatus.generating(current_user)

    GenerateWorkoutJob.perform_later(
      difficulty: difficulty,
      focus: focus,
      requested_duration_seconds: requested_duration_seconds,
      user: current_user
    )
    redirect_to generating_workouts_path
  end

  def show
    @workout = current_user.workouts
                          .includes(workout_exercises: :exercise)
                          .find(params[:id])
  end

  def generating
    status = GenerationStatus.read(current_user)

    return redirect_to new_workout_path if status.nil?
    return redirect_to workout_path(status[:workout_id]) if status[:status] == "ready"

    @failed = status[:status] == "failed"
  end

  private
    def workout_params
      params.expect(workout: [ :difficulty, :requested_duration_seconds, focus: [] ])
    end

    def valid_choices?(**choices)
      workout = Workout.new(**choices)
      workout.valid?
      !workout.errors.attribute_names.intersect?(CHOICE_FIELDS)
    end
end
