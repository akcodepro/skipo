# SKIPO — Design

**Version:** 0.18
**Status:** Exploratory

## Product

A mobile-first AI coach that generates personalised jump-rope workouts and lets users optionally share their completed workouts with the community.

The core experience is:

**Goal → Generate → Workout → Complete → Share**

The social feed is part of V1 but should remain secondary to the workout experience.

---

## Design Principles

### 1. Mobile first

The primary experience is designed for a phone and should not depend on desktop layouts. On laptops, SKIPO shows itself inside a phone frame (the desktop stage) rather than stretching to the window.

### 2. Immediate understanding

The user should quickly understand:

- What they can do
- What the current workout is
- What they need to do next
- How much time remains

### 3. Action over information

The interface should prioritise the next action rather than presenting large amounts of workout data.

### 4. Focus during workouts

The active workout experience should remain visually focused and readable while the user is moving.

### 5. Social without pressure

Sharing a workout should be encouraged but never required.

The app should not make the user feel that every workout needs to become a social post.

### 6. Positive-only feedback

The app should use positive social signals rather than negative ones.

Users can like workouts, but there is no dislike, downvote or other negative reaction.

The goal is to encourage participation and effort rather than create a judgement-oriented environment.

---

## Core Screens

### Home

Purpose:

- Introduce the app
- Let the user choose a goal
- Start the workout-generation flow
- Provide access to the main areas of the app

Primary action:

**Choose a goal**

---

### Workout Generation

Purpose:

- Collect the minimum information needed to generate a workout
- Make the AI feel like a coach rather than a chatbot

The interaction should remain structured and quick.

The user tells the coach what they want. The AI decides the details.

The screen opens with a personal greeting using the user's display name and a short, cheeky subtitle picked at random. If a workout is still in progress, a resume banner sits under the greeting.

Inputs (V1):

- **Duration:** a stepper with a large number and −/+ buttons, from 5 to 30 min in steps of 5. Defaults to 15 min. The buttons disable at each end
- **Focus:** a grid of square icon tiles, multi-select. Fundamentals is shown as a double-width golden tile with a lock: it is always included and cannot be toggled. A short note under the grid explains why. "Mixed" is planned but needs a backend decision first
- **Difficulty:** three stops on a track (Easy, Medium, Hard). Defaults to Medium

Primary action:

**Build workout**, pinned above the tab bar (see Primary actions under UI Direction)

Work/rest intervals, tempo and volume are decided by the AI, not the user.

Later: "anything to include" preferences, a first-use comfort question, Quick Start / Surprise me, adaptive coaching from history.

---

### Generated Workout

Purpose:

- Explain what the AI generated
- Let the user understand the workout before starting

Layout (decided October 2026):

- **Full-bleed Forest hero** reaching the top of the screen, bottom corners rounded. The header sits inside it in its inverse version. It holds the focus chips (Fundamentals always shown, in yellow), the title, three stats (total minutes, moves, level) and the AI's short description. A large tone-on-tone blob adds depth without hurting readability
- **Timeline of moves:** a dot, the exercise name and the jump time per move, with the rest shown as a dashed connector between moves. No rest after the last move
- **Exercise detail sheet:** tapping a move opens a bottom sheet with its category, level, jump and rest times, "What it is", "How to do it" (when written) and a "Demo video coming soon" slot for future visuals
- **Sticky action bar** above the navbar with the **Start workout** button (see Primary actions under UI Direction), always visible. A regenerate button joins it later
- The rhythm strip that sat under the hero was removed (October 2026): it read as stripes and added decoration rather than information

Primary action:

**Start workout**

---

### Active Workout

The most important screen.

Context drives every decision: the user is jumping, and the phone usually sits on a window sill or on the floor a couple of metres away, leaning on whatever is around. Everything must read in half a second from a distance.

Layout (decided October 2026):

- **Full-screen colour by phase:** Get Ready and Cooldown in calm porcelain, Jump in Forest, Rest in yellow. The phase reads from the corner of the eye, without words
- **Draining fill:** the phase colour fills the screen and its level drops as the countdown runs, like a battery. The top edge of the fill is wavy and gently animated: the blob identity lives in the progress itself. Reduced motion is respected
- **Giant countdown:** the biggest element in every phase, with the phase label written once, above it
- **Jump:** the current exercise name only. No "Up next", to keep the screen calm
- **Rest and Get Ready:** "Up next" and the next move. This is where future illustrations will go
- **Cooldown:** "Nice work. Breathe it out."
- **Progress:** one dot per move (done, current larger, upcoming faded) plus "x / xx"
- **Controls:** small round icon buttons, no words. × (leave) top left, pause top right. They are possibilities on the screen, not calls to action
- **No header and no navbar.** The × is the exit

Pause and resume happen in the browser only. Leaving the workout screen ends the session: the user finishes or stops.

Stopping before the end asks for confirmation in a styled sheet, and explains that a stopped workout cannot be shared, so there is no surprise.

The screen stays awake for the whole workout (wake lock). Otherwise the phone locks, and nothing can be seen or heard.

Sound (planned): beeps in the last 3 seconds of every phase except the final one, and the next exercise and the completion message announced with the phone's own voice (Web Speech API). One toggle switches all sound on or off. It lives on the workout screen for now and moves to the profile later.

---

### Workout Complete

Purpose:

- Confirm completion
- Give the user a sense of achievement
- Show useful results
- Offer the option to share the workout

The user should be prompted to share, but sharing must remain optional.

Only completed workouts can be shared. A stopped workout shows a neutral, positive summary of what the user did (for example, the minutes completed), without a share prompt.

The moment should feel joyful (confetti or similar), without overdoing it.

Primary actions:

**Share workout**

**Done**

Layout (decided November 2026, "Complete B" on the canvas, shipped):

- **A card over the finished page.** The page behind it is dimmed (Forest-tinted), the navbar is back, and confetti flies between the dimmed page and the card, so the pieces stay in full colour. The card never scrolls
- **Card 1, celebrate:** "Workout complete" label in orange, the time jumped as the big number ("15 min"), the workout title, and a short congratulation picked at random. **Share workout** (orange) and **Done** (a quiet text button)
- **Card 2, share:** a caption field and a photo picker with an instant preview, both marked "optional" in small Mauve type. **Share to feed** and **Not now**. A back arrow returns to card 1
- **Steps move with buttons, not swipes**, so typing a caption never fights a swipe and skipping is obvious
- **Confetti:** canvas-confetti from both bottom corners, brand colours, with a brand S burst. Respects reduced motion
- **Stopped:** same card, calm. No confetti, no share. Mauve "Workout stopped", "8 of 15 min", a gentle message, **Done** only, and a quiet line: "Only finished workouts can be shared."
- **Where the buttons go:** Done → Progress (the new session at the top of History). Share to feed → the top of the Feed

---

### Social Feed

A community feed of workouts that users chose to share.

The feed should feel like an extension of the workout experience rather than a separate social-media product. A sports app first: enough to see what others did and react to their effort, not every stat.

Layout (decided November 2026, "Feed D" on the canvas; reworked December 2026, "Feed post v2 (#187)" on the canvas):

- **Full width, no cards.** Each post sits on a porcelain block; a thin grey band separates posts. No band between the page title and the first post
- **Same structure for every post, cardless:** avatar, name and relative time (plus a ⋯ on your own posts), then title on the left and duration on the right, then the optional caption, then the focus pills, then the media. The post ends on the media; there is no footer
- **Media, one fixed height (340px) for every post**, so the feed has a steady rhythm:
  - With a photo: a carousel, photo first (edge to edge, cropped to fill), then the move slide. Two small dots show which panel is open
  - Without a photo: the move slide alone
- **The move slide:** white, "12 moves" in the title font, then one rhythm line ("45s on · 30s rest", or ranges like "30–60s on · 15–30s rest" when times vary; the last move's rest doesn't count). Moves are numbered in two columns, filled downwards. When times vary, each move shows its time under its name; when they're all the same, no per-row times. Up to 14 moves without times, 10 with, then "+N more". Times are displayed from the data, so the generator stays free to vary them (pyramids included)
- **The blob:** a brand blob in the slide's top-right corner, tinted by the workout's first focus with the same colours as Progress's focus mix (Forest and Mauve lighter, about 18 %, the light colours about 40 %), turned by a seed from the post's id so each post stays the same while posts vary. Test: you should see "12 moves" before the blob
- **Avatar:** the initial on a brand colour picked from the user's id (Orange, Forest, Mauve, Yellow), so a person always has the same colour. Forest text on the light colours. Profile photos replace it later
- **The like:** a floating pill (thumb and count) in the media's bottom-right corner. Porcelain with a soft shadow on standard backgrounds; dark translucent Forest on photo posts. The thumb sits to the left of the count. Not liked: Mauve outline. Liked: filled Warm Orange (not red: Deep Brick is for errors only). The tap animation starts when the finger lifts (`click`): 1.2× pop, a −12° tilt, and a small burst of brand-colour dots, lasting about 0.4 s. The orange thumb reads as "very Strava" to a first-time viewer: brand colour and like icon are a v1.1 conversation.
- **Fundamentals pill** only when it was the workout's only focus, as on Progress
- **Page title** scrolls away with the content, like Progress. A sticky frosted header is a later decision for every page at once
- **Browse only in V1.** Swiping the carousel is the only interaction besides the like ("+N more" is a label for now; the full-workout sheet is v1.1). Later: tapping a post opens the full workout with "Do this workout"

Comments are outside V1. When they come: a comment icon and count next to the like, plus the latest comments, each with its own like.

### Hiding or showing a post (decided and shipped November 2026, "Hide or show a post" on the canvas)

A shared post is never deleted: it is **hidden** (`hidden_at`) and can be shown again at any time. Sharing a hidden workout again means un-hiding it.

- **The control:** a small visibility dropdown on your own posts only, "On feed ⌄" or "Only me ⌄", with `fa-users` (on the feed) or `fa-user` (only you). Tapping opens a little menu with both options, the current one ticked. It is information first, a control second, so it stays light: outlined, 11px like the pills, Mauve when "Only me". On the Feed, it lives inside a ⋯ menu in the post header (own posts only), which opens downwards; on Progress, it remains the standalone "On feed ⌄" dropdown.
- **Why a dropdown with a chevron:** a plain label didn't look tappable, and the chevron is the familiar "who can see this" pattern. A switch was considered and kept for a future details view: a column of switches down Progress would read like a settings screen
- **The lock icon is not used:** on the Train form, the lock already means "always included, you can't change this"
- **The menu opens upwards on Progress,** so it never ends up under the fixed bottom navbar; the feed's ⋯ menu sits in the post header, so it opens downwards
- **Where it shows:** on Progress, at the right end of the focus pills line, for sessions that have a post (stopped and never-shared rows show nothing; "share a past workout" is US-29). On the Feed, behind the ⋯ in your own posts' header
- **On Progress,** choosing an option flips the dropdown in place, no page jump
- **On the Feed,** choosing "Only me" swaps the whole post for a Forest notice: "Hidden from the feed", "Show it again any time in Progress", and a yellow **Undo**. Undo brings the post back. The notice fades in, then fades and collapses after 6 seconds, so the posts below glide up. Reduced motion is respected
- **Later:** smooth the post → notice swap with the View Transitions API; close the menu on a tap outside; a "my posts" feed filter that shows your hidden posts with "Only me"

---

### History / Progress

Purpose:

- Let the user see previous workouts
- Show meaningful personal progress over time

This is primarily private user data and should remain secondary to the workout experience. It is also the screen that shows the app's value fastest to a visitor (with demo data), so it matters for the recruiter path.

Layout (decided October 2026, "Progress D" on the canvas):

- **Time range switch:** 3M / 1Y / All, top right
- **Activity card (Forest):** "This week" (time and number of workouts) and the total for the range, then the main visual. Swipe between two panels, with two small dots showing which one is open:
  - **Bars:** one thin bar per week (per month for 1Y and All), rounded top and flat base. The current week in orange
  - **Calendar:** one dot per day, bigger for longer sessions, the current week in orange. Missed weeks show as gaps, no extra message needed
- **How you train:** two labelled tiles, "Go-to duration" and "Go-to level" (the most common values, not averages), then one stacked bar, "What you pick on top of Fundamentals", with a legend in percentages. Each pick counts once per session; a session with only Fundamentals counts as "Fundamentals only"
- **History:** full-width rows separated by dividers, no cards. Each row: date, title, time, the first moves ("Basic Bounce · Boxer Step · +6"), then a bottom line with pills for the focuses the user picked (icon plus text) on the left and, for shared sessions, the visibility dropdown on the right

Rules:

- **Human units:** under an hour shows "45 min", from an hour shows "9h 18min"
- **Fundamentals is a default, not a choice:** it is not shown as a pill on every row, only when it was the workout's only focus. Yellow then means "a pure fundamentals day". The focus mix shows what the user picked on top of it
- **Stopped sessions** appear in the history with a quiet treatment: Mauve text "Stopped at 8 of 10 min" and a small orange unclosed ring. Their minutes count in the totals and charts: effort is effort

---

### Desktop stage (decided and shipped December 2026, "How SKIPO introduces itself" on the canvas, #192)

SKIPO is made for phones, but recruiters open it on a laptop. On large screens with a mouse, SKIPO shows itself on a **stage** instead of a stretched mobile layout.

- **Who sees it:** screens at least 1024px wide, with a precise pointer and hover (a mouse). Phones and iPads never do. A script at the top of every app page sends those visitors to `/stage`, unless the page is already inside the stage's frame
- **Middle:** a CSS-drawn iPhone 18 Pro (402×874 screen, island, status bar with the visitor's local time, signal, Wi-Fi and battery drawn as small SVGs). The real app runs inside it, in an iframe, so it behaves exactly as on a phone: mobile layout, fixed navbar and sheets kept inside the frame, login included
- **Left:** the SKIPO wordmark, a headline ("Jump rope workouts, built for you."), a short intro, and a card with the demo login (Jamie) so visitors can try it right there
- **Right:** a QR code to the live app ("Take SKIPO with you"), and two small install guides side by side, iPhone (Safari) and Android (Chrome), so someone who scanned can follow the steps on their phone
- **Background:** Mist, with two soft blobs (Forest-tinted and pale yellow) peeking out from behind the phone. They slowly change shape and drift, so the page feels alive without moving anything that matters. Paused with reduced motion
- **Footer (December 2026, "Stage panel" on the canvas):** a slim Porcelain bar across the bottom, always in view (sticky). On the left, "Built by Alex Kerespars, junior full-stack developer". On the right, GitHub, LinkedIn and Email links (a soft tint on hover), then **Behind the app**, which opens the side panel
- **Behind the app (side panel):** slides in from the right, full height, over a dimmed stage. "Behind the app" label, the title "Built solo, from idea to production", then four tabs:
  - **Why:** one line of story (the Apple Shortcut I built before SKIPO), then a before/after pair: "Before: my Shortcut" (Mist) next to "Now: SKIPO" (Forest outline), each problem facing its fix
  - **What you can do:** the full journey, then cards for Build, Train, Share and Progress
  - **How it's built:** the stack as chips, then cards for Generation, Jobs and Quality
  - **What's next:** cards for the roadmap items that are public (no unannounced work)
  - **Explore the code on GitHub** pinned at the bottom, in the same look as the app's primary actions
  - Closes with Escape, the ✕ or a click on the dimmed stage; a click inside the panel does nothing. Keyboard and screen reader friendly (the dialog is named by its title, the tabs follow the ARIA tabs pattern)
- **Small windows:** the phone scales down with the window height (1, 0.85, 0.74, 0.7), each step sized to fit the shortest window it covers, without changing the app's size inside. Below 1280px wide, the stage drops to two columns: intro and a compact QR block on the left, the phone on the right, the footer across the bottom. When the content is taller than the window, the page scrolls and the footer stays in view
- **Later:** deep links (opening `/feed` on a laptop currently starts the frame at home); the same frame for README screenshots and the showcase GIF; outline icons in the footer, like the canvas; a second pass on the Why copy

### Installing SKIPO (decided and shipped December 2026, #175, US-28)

Friends who tried SKIPO stayed in the browser and didn't know it could live on the home screen. Installation should be easy to find without interrupting workouts.

- **Header button:** "Install" in Smoky Mauve next to the SKIPO wordmark, with a soft shine sweeping across the word every 8 seconds (porcelain and lilac on the inverse header). It replaced the planned pulse, which played unseen under the sign-in flash; the goal is getting SKIPO onto home screens. Respects reduced motion. Hidden when SKIPO already runs as an installed app
- **Android / Chrome:** the button opens the browser's own install dialog (`beforeinstallprompt`, caught by an inline script in the layout's head, which runs before Chrome fires it)
- **iPhone / Safari:** no install button is possible, so the button opens a guide sheet: Menu, Share, View More, Add to Home Screen, Add (the `install-steps` component, shared with the desktop stage). Checked on a real iPhone (iOS 26, compact tab bar). The sheet shows the steps for the visitor's OS (Android or iPhone, by user agent). Android checked on a real phone (Chrome)
- **Landing page:** a quiet underlined hint under the buttons, "Best as an app: add SKIPO to your Home Screen", doing the same as the header button
- **No post-workout prompt:** dropped as too pushy

---

## Primary User Flow

**Home**
↓
**Choose goal**
↓
**Generate workout**
↓
**Review workout**
↓
**Start workout**
↓
**Active workout**
↓
**Complete workout**
↓
**Share?**
↙        ↘
**Share**   **Skip**
↓           ↓
**Feed**    **Done**

Sharing is optional and should never block completion of the workout.

---

## Social Feed Flow

**Complete workout**
↓
**Share prompt**
↓
**Optional photo**
↓
**Publish**
↓
**Workout appears in public feed**
↓
**Hide or show it again, from the Feed or Progress, at any time**

Users can browse the feed independently from completing their own workouts.

### V1 social scope

Include:

- Public feed
- Workout posts
- User identity
- Optional workout photo
- Workout details
- Likes
- Hiding and showing your own posts

Defer:

- Comments
- Direct messaging
- Following / followers
- Complex social profiles
- Social notifications
- Advanced feed algorithms

The goal is to establish the basic community experience without turning V1 into a social-network project.

---

## UI Direction

- Strong visual hierarchy
- Large, prominent numbers
- Generous but controlled spacing
- Rounded UI elements
- Simple icons
- Clear primary actions
- Minimal visual clutter
- Subtle purposeful motion
- High readability during active workouts

### Primary actions (decided December 2026, "Builder: making Build my workout findable" on the canvas)

A screen's main "go" action (Build workout, Start workout) must be visible at first glance on any phone, whatever the screen height or the length of the title above it.

- **Pinned above the tab bar,** full width, never at the end of a long form where it falls below the fold
- **One look:** a Forest pill, the label in Porcelain on the left, a Warm Orange circle with a Forest arrow on the right. It stands out on screens already full of yellow and orange
- **A calm bottom zone:** content fades into Porcelain just above the button (a hint there's more to scroll) and stays hidden below it, so nothing peeks between the button and the tab bar. The page gets enough bottom space for its last field to scroll clear of the button
- Short labels that say the result (verb plus thing): "Build workout", not "Build"
- **Later:** a shine like the Install button, and a button that changes shape on scroll or shows a summary of the choices (15 min · Fundamentals · Medium)

### Navigation

Mobile-native bottom tab bar, styled close to Apple's Liquid Glass.

- Tabs: **Progress · Train · Feed** (Train in the centre, same size as the others)
- Profile accessed via the avatar in the header
- Hidden during workout generation and the active workout, shown again on the complete screen
- Logged-out users see a landing page with sign up / log in, and no tab bar
- Desktop: the app runs inside a phone frame on the desktop stage (see above). iPads get the mobile layout in a centred column (the `.screen` component)
- Glass effect on the nav bar only. It must stay readable over any content and look right on iPhone Safari, where refraction effects may not render
- Active tab set server-side, tap interactions only (no hover-driven behaviour)
- Look (November 2026): light frosted bar at 80% width, a hairline border and a soft two-layer shadow. The active tab is a soft tint with the icon in Warm Orange and the label in Forest. Sits low in the installed app, just clear of the home indicator

### Components

Reusable UI pieces and their naming live in CSS.md. Interactive controls are touch-first: press feedback on tap, no hover-only states.

Avoid:

- Excessive cards
- Excessive shadows
- Excessive gradients
- Excessive glassmorphism
- Excessive pills
- Decorative UI without purpose

---

## Illustration & Iconography

The visual system should eventually include distinctive illustrations and supporting graphic elements.

Illustrations should be:

- Expressive
- Dynamic
- Organic
- Playful
- Consistent with the brand palette

For early implementation, large icons such as Font Awesome can be used as placeholders. Icons are served from the app itself (the `font-awesome-sass` gem), not an external server. SF Symbols can't be used: their licence covers Apple-platform designs only.

Each focus category has its own icon, reused wherever that category appears (Train form tiles, generated workout chips, exercise detail sheet, Progress history pills, Feed pills).

Icons keep one meaning across the app: the lock means "always included" (Fundamentals); `fa-users` / `fa-user` mean "on the feed" / "only me".

Planned spots for exercise illustrations: the exercise detail sheet ("Demo video coming soon" slot) and the Rest and Get Ready phases of the active workout, next to "Up next".

Final illustrations may be created specifically for the project, potentially with external illustration support.

The priority is to establish the product and interaction first rather than blocking development on custom artwork.

---

## Brand Symbol

SKIPO uses a custom, organic S as its primary brand symbol.

The symbol has a bold, dynamic silhouette and can be used independently or alongside the SKIPO wordmark.

### App Icon

The standalone S is the current app icon design.

The editable master is maintained in Affinity.

Colour treatment: see BRAND.md.

### Train tab icon

The Train tab uses the brand S symbol, inline as SVG so it follows the tab's text colour. It reads clearly at tab size (20px).

Progress and Feed keep conventional icons (a chart, a group of people), matching their placeholder pages.

The brand symbol should not be forced into contexts where a conventional icon communicates the action more clearly.

---

## AI Experience

The AI should feel like a **coach**, not a chatbot.

Workout generation should primarily use structured UI rather than a conventional chat interface.

The generated result should clearly communicate:

- What the workout is
- Why it was generated
- How long it takes
- What the user needs to do
- How difficult it is

The AI should encourage without becoming cheesy or overly verbose.

### Exercise library

The AI can only pick exercises from a global library. Each exercise has one home category and a difficulty (1 to 3).

Categories: Fundamentals · Footwork · Rhythm & Coordination · Power · Technical · Freestyle

Fundamentals exercises are always part of the candidate pool, whatever the user picks.

Users never "graduate": every category stays available, whatever their experience. Category labels live in the UI and can change without touching data (for example, "Rhythm & Coordination" shows as "Rhythm" on the Train form).

---

## Achievement

Completion should feel rewarding without turning the app into a game.

Useful achievement signals include:

- Completed workout
- Workout duration
- Progress
- Streaks
- Personal bests

Achievement should support motivation rather than distract from the workout.

---

## Visual Content

Early visual explorations are intended to establish overall coherence between:

- Colour
- Typography
- Layout
- Hierarchy
- Personality

They are not intended to define exact content, copy, navigation or final component structure.

Content and UI details should be refined during implementation.

Mockups for the generated workout, the active workout, the Progress tab, the Feed, the workout complete screen, hiding a post, the desktop stage, installing SKIPO, the Build button and the stage panel live on the "SKIPO generated workout options" canvas.

---

## Current Decisions

- Mobile-first
- AI-generated jump-rope workouts
- Structured coach experience rather than chat-first
- Public social feed included in V1
- Sharing is optional
- Workout sharing prompted after completion
- Likes included in V1
- Comments deferred
- Large numbers are visually important
- Active workout is the highest-priority experience
- Short, clear primary flows
- Energetic but focused interface
- Achievement without excessive gamification
- Custom illustrations are desirable but not a development blocker
- Placeholder icons can be used during early implementation
- Bottom tab bar navigation: Progress · Train · Feed, Liquid Glass style, orange active icon
- Generation inputs: duration stepper (default 15 min), focus tiles (multi-select, Fundamentals always included), difficulty picker (default Medium)
- Allowed durations are defined once, on the Workout model, and validated server-side
- Global exercise library with categories and difficulty
- Pause/resume in the browser only; stopped workouts cannot be shared
- AI: RubyLLM with Mistral (paid API since November 2026), structured output validated in code
- Custom organic S established as the primary brand symbol
- Train tab uses the S symbol; Progress and Feed use conventional icons
- Front-end conventions (BEM, one block per file, components) documented in CSS.md
- Generated workout: full-bleed Forest hero, timeline of moves, exercise detail sheet, sticky Start button. No rhythm strip
- Active workout: full-screen colour by phase, draining fill with an animated wavy edge, giant countdown, move dots, icon controls, no header or navbar, screen kept awake
- Sound: countdown beeps and spoken exercise names, behind one on/off toggle
- Progress: 3M / 1Y / All, weekly bars with a swipe to a calendar, "How you train", full-width history. Human units, Fundamentals shown only when it was the only focus, stopped sessions shown quietly and counted
- Workout complete: a card over the dimmed page with confetti in between, celebrate then share (caption and photo together, both optional), buttons not swipes. Done → Progress, Share → Feed. Stopped: calm, no share
- Feed: cardless posts on Mist bands, one post structure ending on the media (photo carousel or the move slide, 340px), a seeded brand blob tinted by focus, numbered moves with times only when they vary, a floating like pill. Browse only in V1
- Posts are hidden, never deleted: "On feed / Only me" (`fa-users` / `fa-user`), in a ⋯ menu on your own feed posts and as a dropdown on Progress; hiding from the Feed shows an Undo notice that fades
- Laptops and desktops get the desktop stage: the real app in a CSS-drawn phone frame, an intro with the demo login, a QR code with install steps, and a sticky footer opening a "Behind the app" side panel (Why, What you can do, How it's built, What's next)
- Installing SKIPO: an "Install" button with a shine in the header and a hint on the landing page, both opening Chrome's dialog or a guide sheet for the visitor's OS; no post-workout prompt
- Primary actions: one pinned "go" button per screen (Forest pill, orange arrow circle) above the tab bar, with a calm bottom zone

---

## Open Questions

- Exact home screen structure
- Feed ordering / pagination
- AI coach interaction
- Final illustration approach
- Error and loading states
- What "Mixed" focus means for the generator
- Sticky frosted header (SKIPO + Log out, and possibly page titles) on every page, or scroll away?
- Brand colour and like icon: something less "Strava" (v1.1)
