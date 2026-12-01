puts ""
puts "🌱 Seeding Jamie's demo posts..."

demo_user = User.find_by!(email: "jumper@example.com")

sessions = demo_user.workout_sessions
  .completed
  .where(started_at: ...Date.current.beginning_of_day)
  .order(started_at: :desc)
  .limit(3)

captions = [
  "Starting to feel the progress. Keeping at it.",
  "A good session. Happy with how that went.",
  "Not every session is a perfect one, but they all count."
]

photo_path = Rails.root.join("db/seeds/images/posts/jamie.jpg")

sessions.each_with_index do |session, index|
  attributes = {
    user: demo_user,
    workout_session: session,
    caption: captions[index],
    created_at: session.completed_at + (5 + index).minutes
  }

  attributes[:hidden_at] = Time.current if index == 2

  post = SharedWorkout.create!(attributes)

  if index == 0 && File.file?(photo_path)
    File.open(photo_path) do |file|
      post.photo.attach(
        io: file,
        filename: "jamie.jpg",
        content_type: "image/jpeg"
      )
    end

    puts "  📸 Photo attached to Jamie's newest post."
  elsif index == 0
    puts "  ⚠️ jamie.jpg not found, Jamie's post has no photo."
  end
end

# Move a community post without a photo to the top of the feed
community_emails = FIRST_NAMES.map { |name| "#{name.downcase}@example.com" }

community_post = SharedWorkout
  .where(user: User.where(email: community_emails))
  .where.missing(:photo_attachment)
  .order(created_at: :desc)
  .first

if community_post
  community_post.update!(created_at: 30.minutes.ago)

  puts "  ⬆️ #{community_post.user.display_name}'s post moved to the top of the feed."
end

puts "  🆕 #{sessions.size} Jamie posts created."
