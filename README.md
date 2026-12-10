# SKIPO

AI-generated jump rope workouts, built around what you actually want to train.

**Live demo:** [SKIPO on Heroku](https://skipo-app-3be98c580ead.herokuapp.com)

Demo account: `jumper@example.com` / `letsjump`

![SKIPO screens: workout builder, generated workout, active session, progress, feed](docs/screenshots.webp)

## Why SKIPO

Every jump rope app I tried was a Tabata timer with a rope icon. I wanted workouts built around what I wanted to work on that day, so I built one. You pick a duration, the skills to focus on and a difficulty. SKIPO generates a structured workout and coaches you through it.

## What works today

- **Generate** a workout from duration, focus and difficulty (Mistral via RubyLLM)
- **Train** with work and rest timers, pause and stop
- **Finish** on a celebration screen, then share it to the feed with an optional caption and photo
- **Progress:** weekly and monthly activity, a calendar, how you train, and full history including stopped sessions
- **Feed:** posts from other jumpers with photos, the workout's moves and likes. Your own posts can be hidden and shown again at any time
- **On a laptop**, SKIPO opens in a phone frame, with a QR code to take it to your phone.
- **Install** SKIPO on your phone's home screen: Chrome's own dialog on Android, a step-by-step guide on iPhone

**Next:** a short demo GIF of the whole journey.

## How generation works

1. **Ruby builds the frame.** Before the LLM is called, Ruby picks the allowed exercises (focus, Fundamentals, difficulty), the number of moves and the acceptable duration range. Early versions came back up to 40% off the requested length.
2. **The schema limits the output.** Exercise names are an enum of the candidates, so the model can't invent "Criss-Crosses" when the library says "Criss-Cross".
3. **Ruby repairs, then validates.** Timings within 20% get scaled back into range; anything worse, or a workout breaking the rules, is rejected.
4. **A background job runs it** (Solid Queue) and retries once on an AI error. The job records its status (generating, ready or failed) in the cache for ten minutes, so the loading screen can recover after a refresh or a dropped connection. A Turbo Stream swaps the screen live when you're watching. Any other error fails straight away, so nobody waits on a spinner forever.

## Engineering decisions

- **One Postgres database.** Solid Cache, Queue and Cable share the primary database instead of Rails 8's separate ones, so the app runs on a single small instance.
- **Queries stay flat.** The feed loads 28 posts with authors, photos, workouts and exercises in 11 queries, using nested `includes`.
- **Plan vs attempt.** A `Workout` is the generated plan, a `WorkoutSession` is one attempt at it. Failed generations never touch the database. Data model: [schema.dbml](docs/schema.dbml), [DB.md](docs/DB.md).
- **CI on every PR:** RuboCop, Brakeman, bundler-audit, importmap audit, the test suite (Minitest) and a fresh seed run.
- **One branch and PR per card,** BEM for SCSS ([CSS.md](docs/CSS.md)). Product and design docs live in [docs/](docs).
- **Safe to leave public.** Choices are validated before any AI call, generation is rate-limited per IP, the demo account can't be changed, and the Mistral model version is pinned.

## Stack

Rails 8.1, PostgreSQL, Devise, Turbo, Stimulus, Sass with Bootstrap, importmap, RubyLLM with Mistral, Solid Queue, Solid Cable, Solid Cache, Active Storage with Cloudinary, Minitest, GitHub Actions, Heroku.

## Run it locally

Requires Ruby 3.3.14, PostgreSQL and a Mistral API key. `MISTRAL_MODEL` is optional (it defaults to the pinned version)

```bash
git clone https://github.com/akcodepro/skipo.git
cd skipo
bin/setup --skip-server
```

Add a `.env` at the root with `MISTRAL_API_KEY=your_key`, then:

```bash
bin/dev        # start the app
bin/rails test # run the tests
bin/ci         # run the full CI pipeline
```

Uploads are stored on disk in development, so Cloudinary is only needed in production.
