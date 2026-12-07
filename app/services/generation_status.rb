class GenerationStatus
  EXPIRATION = 10.minutes

  def self.generating(user)
    Rails.cache.write(key(user), { status: "generating" }, expires_in: EXPIRATION)
  end

  def self.ready(user, workout)
    Rails.cache.write(
      key(user),
      { status: "ready", workout_id: workout.id },
      expires_in: EXPIRATION
    )
  end

  def self.failed(user)
    Rails.cache.write(key(user), { status: "failed" }, expires_in: EXPIRATION)
  end

  def self.read(user)
    Rails.cache.read(key(user))
  end

  def self.key(user)
    "workout_generation_status:#{user.id}"
  end

  private_class_method :key
end
