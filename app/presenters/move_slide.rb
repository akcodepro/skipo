class MoveSlide
  def initialize(workout)
    @workout_exercises = workout.workout_exercises.to_a
  end

  def count
    @workout_exercises.size
  end

  def show_times?
    @workout_exercises.map(&:duration_seconds).uniq.size > 1
  end

  def moves
    @workout_exercises.first(show_times? ? 10 : 14)
  end

  def more
    count - moves.size
  end

  def subline
    on_times = @workout_exercises.map(&:duration_seconds)
    rest_times = @workout_exercises.map(&:rest_seconds)[0...-1]

    "#{format_times(on_times)} on · #{format_times(rest_times)} rest"
  end

  private
    def format_times(times)
      times = times.compact.uniq

      return "#{times.first}s" if times.size == 1

      min, max = times.minmax
      "#{min}–#{max}s"
    end
end
