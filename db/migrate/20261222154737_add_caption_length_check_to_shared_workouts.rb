class AddCaptionLengthCheckToSharedWorkouts < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :shared_workouts, "char_length(caption) <= 100",
                          name: "shared_workouts_caption_length"
  end
end
