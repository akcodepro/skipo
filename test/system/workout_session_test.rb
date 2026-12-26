require "application_system_test_case"

class WorkoutSessionTest < ApplicationSystemTestCase
  setup do
    @user = User.create!(display_name: "Alex", email: "alex@example.com", password: "password123")
    sign_in @user

    @workout = Workout.create!(
      user: @user, title: "Tiny Workout", focus: [ "footwork" ],
      difficulty: 2, requested_duration_seconds: 600
    )
    exercise = Exercise.create!(name: "Test Bounce", category: :fundamentals, difficulty: 2)
    # One 1-second move and 1 second of rest: the whole workout lasts about 7 s
    WorkoutExercise.create!(workout: @workout, exercise: exercise, position: 1,
                            duration_seconds: 1, rest_seconds: 1)

    @session = WorkoutSession.create!(user: @user, workout: @workout,
                                      status: :in_progress, started_at: Time.current)
  end

  test "a workout runs to the end and is saved as completed" do
    visit workout_session_path(@session)
    assert_text(/get ready/i)

    # The summary card, not the timer's own "Workout complete!" label:
    # it only appears once the server has saved the session
    assert_selector ".workout-complete__card", wait: 20
    assert @session.reload.completed?
  end

  test "pausing stops the clock and resuming carries on to the end" do
    visit workout_session_path(@session)
    assert_text(/get ready/i)

    click_button "Pause workout"   # the button's aria-label
    paused_at = find("[data-workout-timer-target='seconds']").text
    sleep 2
    assert_equal paused_at, find("[data-workout-timer-target='seconds']").text

    click_button "Resume workout"
    assert_selector ".workout-complete__card", wait: 20
    assert @session.reload.completed?
  end

  test "a finish made offline is kept and saved when the connection returns" do
    visit workout_session_path(@session)
    assert_text(/get ready/i)

    page.driver.browser.network_conditions = { offline: true, latency: 0, throughput: 0 }

    assert_text "Not saved yet", wait: 20
    assert @session.reload.in_progress?   # nothing reached the server

    # Back online: the browser's online event triggers the retry by itself
    page.driver.browser.network_conditions = { offline: false, latency: 0, throughput: 0 }

    assert_selector ".workout-complete__card", wait: 20
    assert @session.reload.completed?
  end
end
