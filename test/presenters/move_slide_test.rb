require "test_helper"

class MoveSlideTest < ActiveSupport::TestCase
  setup do
    @user = create_user
    @exercise = Exercise.create!(name: "Test Move", category: :fundamentals, difficulty: 1)
  end

  test "same times: one rhythm line, no per-row times, every move shown" do
    slide = MoveSlide.new(build_workout(on: [ 45 ] * 8, rest: 30))

    assert_equal 8, slide.count
    assert_equal "45s on · 30s rest", slide.subline
    assert_not slide.show_times?
    assert_equal 8, slide.moves.size
    assert_equal 0, slide.more
  end

  test "varying times: ranges, per-row times, cut at 10" do
    on = [ 30, 40, 50, 60, 60, 50, 40, 30, 40, 50, 60, 50, 40, 30 ]
    slide = MoveSlide.new(build_workout(on: on, rest: 30))

    assert_equal 14, slide.count
    assert_equal "30–60s on · 30s rest", slide.subline
    assert slide.show_times?
    assert_equal 10, slide.moves.size
    assert_equal 4, slide.more
  end

  test "blob focus uses the first non-fundamentals focus" do
    slide = MoveSlide.new(
      build_workout(on: [ 45 ], rest: 30, focus: [ "fundamentals", "power" ])
    )

    assert_equal "power", slide.blob_focus
  end

  test "blob focus defaults to fundamentals" do
    slide = MoveSlide.new(
      build_workout(on: [ 45 ], rest: 30, focus: [ "fundamentals" ])
    )

    assert_equal "fundamentals", slide.blob_focus
  end

  test "rows are half the displayed moves rounded up" do
    slide = MoveSlide.new(build_workout(on: [ 45 ] * 8, rest: 30))

    assert_equal 4, slide.rows
  end

  test "timed slide rows are based on the displayed moves" do
    on = [ 30, 40, 50, 60, 60, 50, 40, 30, 40, 50, 60, 50, 40, 30 ]
    slide = MoveSlide.new(build_workout(on: on, rest: 30))

    assert_equal 5, slide.rows
  end

  private
    def build_workout(on:, rest:, focus: [ "fundamentals" ])
      workout = @user.workouts.create!(
        title: "Test workout",
        focus: focus,
        difficulty: 2,
        requested_duration_seconds: 600
      )
      on.each_with_index do |seconds, index|
        last = index == on.size - 1
        workout.workout_exercises.create!(
          exercise: @exercise, position: index + 1, duration_seconds: seconds, rest_seconds: last ? 0 : rest
        )
      end
      workout
    end
end
