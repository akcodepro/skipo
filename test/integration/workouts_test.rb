require "test_helper"

class WorkoutsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(
      display_name: "Alex",
      email: "alex@example.com",
      password: "password123"
    )
    sign_in @user

    @workout = @user.workouts.create!(
      title: "Morning Strength",
      description: "A quick strength workout",
      requested_duration_seconds: 600,
      focus: [ "fundamentals" ],
      difficulty: 2
    )
  end

  test "submitting the train form enqueues a generation job and redirects" do
    assert_enqueued_with(job: GenerateWorkoutJob) do
      post workouts_path, params: {
        workout: {
          requested_duration_seconds: 600,
          focus: [ "fundamentals" ],
          difficulty: 3
        }
      }
    end

    assert_redirected_to generating_workouts_path
  end

  test "defaults to fundamentals when no focus is selected" do
    assert_enqueued_with(
      job: GenerateWorkoutJob,
      args: ->(args) { args.first[:focus] == [ "fundamentals" ] }
    ) do
      post workouts_path, params: {
        workout: {
          requested_duration_seconds: 600,
          focus: [ "" ],
          difficulty: 3
        }
      }
    end
    assert_redirected_to generating_workouts_path
  end
  test "shows the user's own workout" do
    get workout_path(@workout)

    assert_response :success
    assert_select "h1", @workout.title
  end

  test "does not show another user's workout" do
    other_workout = create_other_workout

    get workout_path(other_workout)

    assert_response :not_found
  end

  test "shows the banner for a recent in-progress session" do
    create_workout_session

    get new_workout_path

    assert_response :success
    assert_select ".resume-banner"
  end

  test "hides the banner for an old in-progress session" do
    create_workout_session(started_at: 2.hours.ago)

    get new_workout_path

    assert_response :success
    assert_select ".resume-banner", count: 0
  end

  test "hides another user's in-progress session" do
    other_workout = create_other_workout

    create_workout_session(
      user: other_workout.user,
      workout: other_workout
    )

    get new_workout_path

    assert_response :success
    assert_select ".resume-banner", count: 0
  end

    test "a duration that isn't offered enqueues nothing" do
    assert_no_enqueued_jobs do
      post workouts_path, params: {
        workout: { requested_duration_seconds: 42, focus: [ "fundamentals" ], difficulty: 2 }
      }
    end

    assert_redirected_to new_workout_path
    assert_not_nil flash[:alert]
  end

  test "a difficulty that doesn't exist enqueues nothing" do
    assert_no_enqueued_jobs do
      post workouts_path, params: {
        workout: { requested_duration_seconds: 600, focus: [ "fundamentals" ], difficulty: 9 }
      }
    end

    assert_redirected_to new_workout_path
  end

  test "a focus that doesn't exist enqueues nothing" do
    assert_no_enqueued_jobs do
      post workouts_path, params: {
        workout: { requested_duration_seconds: 600, focus: [ "backflips" ], difficulty: 2 }
      }
    end

    assert_redirected_to new_workout_path
  end

  test "the 11th generation in a day is turned away" do
    params = { workout: { requested_duration_seconds: 600, focus: [ "fundamentals" ], difficulty: 2 } }

    10.times { post workouts_path, params: params }

    assert_no_enqueued_jobs do
      post workouts_path, params: params
    end

    assert_redirected_to new_workout_path
    assert_not_nil flash[:alert]
  end

  test "starting a generation marks it as generating" do
    post workouts_path, params: {
      workout: { requested_duration_seconds: 600, focus: [ "fundamentals" ], difficulty: 2 }
    }

    assert_equal "generating", GenerationStatus.read(@user)[:status]
  end

  test "the loading screen sends you to the Train form when nothing is generating" do
    get generating_workouts_path

    assert_redirected_to new_workout_path
  end

  test "the loading screen sends you to the workout once it is ready" do
    GenerationStatus.ready(@user, @workout)

    get generating_workouts_path

    assert_redirected_to workout_path(@workout)
  end

  test "the loading screen shows the failure after a failed generation" do
    GenerationStatus.failed(@user)

    get generating_workouts_path

    assert_response :success
    assert_select ".workout-state--error"
  end

  test "the loading screen shows the spinner without the navbar while generating" do
    GenerationStatus.generating(@user)

    get generating_workouts_path

    assert_response :success
    assert_select ".workout-state__indicator"
    assert_select ".liquid-navbar", count: 0
  end

  private
    def create_other_user
      User.create!(
        display_name: "Jamie",
        email: "jamie@example.com",
        password: "password123"
      )
    end

    def create_other_workout
      create_other_user.workouts.create!(
        title: "Jamie's Workout",
        description: "A private workout",
        requested_duration_seconds: 600,
        focus: [ "fundamentals" ],
        difficulty: 2
      )
    end

    def create_workout_session(user: @user, workout: @workout, started_at: Time.current)
      WorkoutSession.create!(
        user: user,
        workout: workout,
        status: :in_progress,
        started_at: started_at
      )
    end
end
