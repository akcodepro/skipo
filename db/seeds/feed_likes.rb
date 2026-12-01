puts ""
puts "🌱 Seeding feed likes..."

created_count = 0

# Get the demo users (10 feed users + Jamie)
demo_emails = FIRST_NAMES.map { |name| "#{name.downcase}@example.com" }
demo_emails << "jumper@example.com"

demo_users = User.where(email: demo_emails)
jamie = User.find_by!(email: "jumper@example.com")

# Only retrieve posts belonging to demo users
demo_posts = SharedWorkout.where(user: demo_users)

demo_posts.find_each do |post|
  # Exclude the post author from potential likers
  potential_likers = demo_users.where.not(id: post.user_id)
  liker_count = potential_likers.count

  # Guarantee at least 3 likes on Jamie's posts
  minimum_likes = post.user_id == jamie.id ? 3 : 0

  likers = potential_likers.sample(rand(minimum_likes..liker_count))

  likers.each do |user|
    Like.create!(
      user: user,
      shared_workout: post
    )

    created_count += 1
  end
end

puts "  👍 #{created_count} likes created."
puts "  📊 #{Like.count} total likes."
