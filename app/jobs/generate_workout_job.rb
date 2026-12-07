class GenerateWorkoutJob < ApplicationJob
  queue_as :default

  after_discard do |job, error|
    user = job.arguments.first[:user]

    GenerationStatus.failed(user)

    Rails.logger.error("GenerateWorkoutJob failed for user #{user.id}: #{error.class}: #{error.message}")

    Turbo::StreamsChannel.broadcast_replace_to(
      [ user, :workout_generation ],
      target: "workout_generation",
      partial: "workouts/generation_failed"
    )
  end

  discard_on StandardError

  retry_on WorkoutGenerator::GenerationError, attempts: 2

  def perform(user:, focus:, difficulty:, requested_duration_seconds:)
    workout = WorkoutGenerator.new(
      user: user,
      focus: focus,
      difficulty: difficulty,
      requested_duration_seconds: requested_duration_seconds
    ).call

    GenerationStatus.ready(user, workout)

    Turbo::StreamsChannel.broadcast_replace_to(
      [ user, :workout_generation ],
      target: "workout_generation",
      partial: "workouts/generated",
      locals: { workout: workout }
    )
  end
end
