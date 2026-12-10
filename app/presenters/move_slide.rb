class MoveSlide
  def initialize(workout)
    @workout = workout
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
    on_times = format_times(@workout_exercises.map(&:duration_seconds))
    rest_times = format_times(@workout_exercises.map(&:rest_seconds)[0...-1])

    parts = []
    parts << "#{on_times} on" if on_times.present?
    parts << "#{rest_times} rest" if rest_times.present?

    parts.join(" · ")
  end

  def blob_focus
    @workout.focus.find { |focus| focus != "fundamentals" } || "fundamentals"
  end

  def rows
    (moves.size / 2.0).ceil
  end

  private
    def format_times(times)
      return "" if times.empty?

      times = times.compact.uniq

      return "#{times.first}s" if times.size == 1

      min, max = times.minmax
      "#{min}–#{max}s"
    end
end
