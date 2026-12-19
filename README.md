# SKIPO

**Jump rope workouts, built for you.** Pick how long, what to work on and how hard. AI builds the workout, SKIPO coaches you through it, then you share it and watch your progress grow.

[![CI](https://github.com/akcodepro/skipo/actions/workflows/ci.yml/badge.svg)](https://github.com/akcodepro/skipo/actions/workflows/ci.yml)
![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white)
![Rails 8.1](https://img.shields.io/badge/Rails-8.1-D30001?logo=rubyonrails&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Hotwire](https://img.shields.io/badge/Hotwire-Turbo%20%2B%20Stimulus-25483E)
![Mistral](https://img.shields.io/badge/AI-Mistral-F27C45)

<p align="center">
  <img src="docs/skipo-showcase.gif" alt="SKIPO in 25 seconds: pick a workout, AI picks the rope moves, jump, share it, track your progress" width="640">
</p>

## Try it

<img src="docs/qr.png" alt="QR code to open SKIPO on your phone" width="140" align="right">

**[skipo.alexkerespars.dev](https://skipo.alexkerespars.dev)**, best on your phone: scan the code, or open it on a laptop and SKIPO shows itself in a phone frame with the same QR.

Demo account: `jumper@example.com` / `letsjump`

<br clear="right">

## Why SKIPO

Every jump rope app I tried was a Tabata timer with a rope icon. I wanted workouts built around what I wanted to work on that day, so I built one. You pick a duration, the skills to focus on and a difficulty. SKIPO generates a structured workout and coaches you through it.

## What works today

The **full journey works end to end**, live: generate → train → finish → share → feed → progress.

- **Generate** a workout from duration, focus and difficulty (Mistral via RubyLLM)
- **Train** with work and rest timers, pause and stop
- **Finish** on a celebration screen, then share it to the feed with an optional caption and photo
- **Progress:** weekly and monthly activity, a calendar, how you train, and full history including stopped sessions
- **Feed:** posts from other jumpers with photos, the workout's moves and likes. Your own posts can be hidden and shown again at any time
- **On a laptop**, SKIPO opens in a phone frame, with a QR code to take it to your phone
- **Install** SKIPO on your phone's home screen: Chrome's own dialog on Android, a step-by-step guide on iPhone

## How generation works

1. **Ruby builds the frame.** Before the LLM is called, Ruby picks the allowed exercises (focus, Fundamentals, difficulty), the number of moves and the acceptable duration range. Early versions came back up to 40% off the requested length.
2. **The schema limits the output.** Exercise names are an enum of the candidates, so the model can't invent "Criss-Crosses" when the library says "Criss-Cross".
3. **Ruby repairs, then validates.** Timings within 20% get scaled back into range; anything worse, or a workout breaking the rules, is rejected.
4. **A background job runs it** (Solid Queue) and retries once on an AI error. The job records its status (generating, ready or failed) in the cache for ten minutes, so the loading screen can recover after a refresh or a dropped connection. When it's done, the job tells the loading page to refresh itself, so watching live and arriving late go through the same code. Any other error fails straight away, so nobody waits on a spinner forever.

## Engineering decisions

- **One Postgres database.** Solid Cache, Queue and Cable share the primary database instead of Rails 8's separate ones, so the app runs on a single small instance.
- **Jobs run inside the web dyno, as threads.** Heroku's metrics showed the 512 MB dyno swapping overnight with nobody using it: Solid Queue was forking full copies of Rails next to Puma. One change at a time, measured the next day each time, ended with Solid Queue in async mode (threads inside Puma): from 500+ MB and climbing to a flat 200 MB, with no extra dyno.
- **Queries stay flat.** The feed loads 28 posts with authors, photos, workouts and exercises in 11 queries, using nested `includes`.
- **Logic out of the views.** Decisions a view needs (how many moves to show, how to word the rhythm) live in small, tested presenters in `app/presenters`.
- **Plan vs attempt.** A `Workout` is the generated plan, a `WorkoutSession` is one attempt at it. Failed generations never touch the database. Data model: [schema.dbml](docs/schema.dbml), [DB.md](docs/DB.md).
- **CI on every PR:** RuboCop, Brakeman, bundler-audit, importmap audit, the test suite (Minitest) and a fresh seed run.
- **One branch and PR per card,** BEM for SCSS ([CSS.md](docs/CSS.md)). Product and design docs live in [docs/](docs).
- **Safe to leave public.** Choices are validated before any AI call, generation is rate-limited per IP, the demo account can't be changed, and the Mistral model version is pinned.

## Stack

| For | Built with |
|---|---|
| App | Ruby 3.3, Rails 8.1, PostgreSQL |
| Front end | Turbo, Stimulus, importmap, Sass with Bootstrap (BEM) |
| AI | RubyLLM with Mistral |
| Jobs, live updates, cache | Solid Queue, Solid Cable, Solid Cache (one database) |
| Accounts | Devise |
| Photos | Active Storage with Cloudinary |
| Tests and CI | Minitest, GitHub Actions (RuboCop, Brakeman, bundler-audit) |
| Hosting | Heroku |

## What's next

- **More varied workouts:** real differences between generations, including structures like pyramids
- **Feed:** double-tap a photo to like, see who liked a post, open a post's full workout
- **Share a past workout** straight from Progress
- **Sound cues** for work and rest
- **Pick up where you left off** if the page reloads mid-workout

## Run it locally

Requires Ruby 3.3.14, PostgreSQL and a Mistral API key. `MISTRAL_MODEL` is optional (it defaults to the pinned version).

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
