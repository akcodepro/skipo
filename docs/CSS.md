# SKIPO: CSS conventions

**Version:** 0.11

## Naming: BEM

- **Block:** a thing that makes sense on its own and could live on another page. `.resume-banner`
- **Element:** a part that only makes sense inside its block, joined with `__`. `.resume-banner__text`
- **Modifier:** a variant or state of a block or element, joined with `--` (two hyphens, always). `.button--small`, `.choice-tile--locked`
- Name by what it **is** or **does**, never by how it looks. `.button--primary`, not `.button--orange`
- Style classes only. No tag selectors inside a block (`.resume-banner p`), and no position-based selectors (`> span:first-child`). Give the element a class instead. **Exception:** markup you can't add classes to (the rqrcode SVG in `.stage__qr`), with a comment saying why
- A block never styles another block. Combine them in the HTML: `class="button button--secondary button--small"`
- **Mix** for spacing: a parent's element can sit on a child block (`class="button button--primary auth__action"`) to position it. The parent's element only does positioning (margin, alignment), never colours or sizes
- States are modifiers too (`__link--active`, `field--invalid`), never `is-active`. Build conditional classes with `class_names`
- Elements live **inside** their block in the HTML. If a piece sits outside, wrap both in the block
- Different screens get different blocks, even when they share a page (the active workout and its summary)
- Something that **replaces** another block (the hidden notice replacing a feed post) is its own block, not an element of the thing it replaces
- Modifiers of an element sit inside that element's rule: `&__option { &--current {} }`
- The same element in two contexts (`stage__text` in the intro and the aside) can be targeted with `&__aside &__text` inside a media query; keep it rare

## Files

- One block per file, file name = block name: `.resume-banner` lives in `_resume_banner.scss`
- `components/`: blocks reused, or likely to be reused, across pages
- `pages/`: blocks used on one page only
- `config/`: variables only (colours, fonts, layout, Bootstrap overrides). Produces no CSS on its own
- `_base.scss`: global element rules (`body`), imported after Bootstrap
- Every new file gets imported in its folder's `_index.scss`
- Inside a block: base declarations first, then media queries, then modifiers, then elements (Sass warns about declarations after nested rules). One block = one rule, never two `.block {}` rules in a file
- Measurements a component depends on (the device frame) live as Sass variables at the top of its file

## Gotchas

- simple_form wraps each item of `f.collection_check_boxes` / `f.collection_radio_buttons` in a `<span>`. Pass `{ item_wrapper_tag: false }` as the options hash to remove it
- simple_form's `f.button` takes the button **type** first (`f.button :submit`) and adds Bootstrap's `btn` class. For a plain submit, use Rails' `f.submit` with our `.button` classes. For a submit with HTML inside (an icon), use `button_tag type: "submit"` inside the form: a submit button belongs to the form it **sits in** in the HTML, wherever CSS paints it (`position: fixed` included)
- **`button_to` with a block:** the URL comes first, the label comes from the block (`button_to path, class: ..., form: { class: ... } do`)
- **Pages switch layout classes with notes:** a view says `content_for :action_bar, true`, the layout reads `content_for?(:action_bar)` in `<main>`'s `class_names`. It works because the view renders before the layout
- **Two modifiers setting the same property:** the later one in the file wins, and nobody reading the HTML can tell which. One look modifier per element (`button--action`, not `button--primary button--action`)
- **A decoration that reaches past its element:** a negative `bottom` pushes it below (`.action-bar::before` reaches the screen's bottom edge with `calc(-1 * (gap + navbar + navbar-bottom))`)
- simple_form forms use our own `:field` wrapper (`simple_form_for ..., wrapper: :field`), defined once in the simple_form initializer. It outputs `.field` BEM classes instead of Bootstrap's. Initializer changes need a server restart
- `link_to` takes `class:` directly. `html: { class: }` is a `simple_form_for` option, and on `link_to` it just outputs an `html` attribute
- **`button_to` generates a `<form>`.** `class:` styles the button; style the form with `form_class:` (usually `margin: 0`, sometimes `display: flex`). In a flex row, the **form** is the flex item, so `flex-shrink: 0` goes on the form, not the button
- **Bootstrap reserves common class names:** `.progress`, `.card`, `.alert`, `.badge`, `.nav`, `.modal`, `.toast`, `.btn` and more. A block named like one of them inherits Bootstrap styles (the Progress page once collapsed into a 1rem grey bar). When a block looks styled before you wrote any CSS for it, check DevTools for a Bootstrap rule, then rename the block (`.progress-page`)
- **Bootstrap sets `box-sizing: border-box` everywhere:** padding and borders sit **inside** the width. For a frame around content of an exact size (the phone bezel around a 402px screen), use `box-sizing: content-box`, so the padding goes outside
- When CSS "should work" but doesn't, read the real DOM tree in DevTools, not the ERB
- **An attribute written twice keeps the first value.** Two `data-flash-dismissing-class` on one element: the browser uses the first and ignores the second, silently
- **Comments in views:** `<%# … %>`, not `<!-- … -->`. HTML comments are sent to every visitor's browser
- **Safari shows broken images after a server restart** (cached 304 responses for files that changed): hard reload, or Develop → Disable Caches while working
- Sizing a child is the parent's job: prefer making the parent flex or grid over `height: 100%`
- **Absolutely positioned decorations inside a grid** (blobs): without `position: absolute` they become grid items and take cells
- **`grid-template-areas`** draws the layout as a text map; each element gets a `grid-area` name. Repeating a name across rows makes an element span them (the phone spanning intro and aside)
- Grow or shrink things on state changes with `transform: scale()`, not `width`/`height`, so nothing around them moves
- **Shrinking something visually without changing its real size** (the phone and its iframe, so the app still sees 402px): the `scale` property. The page still reserves the unscaled space, so give it back with a negative margin: `margin-bottom: calc((var(--device-scale, 1) - 1) * #{$device-frame-height})`
- **`calc()` needs spaces around `+` and `-`.** `var(--x) -1` is two values, not a subtraction: the whole `calc()` is invalid and silently ignored
- **Mixing units inside `clamp()` / `min()` / `max()`** (`2.4vw + 10px`): wrap the sum in `calc()`, or Sass tries to compute it at build time and fails ("Incompatible units"). `#{$sass-var}` drops a Sass variable into a CSS `calc()`
- **Fluid sizes:** `clamp(min, preferred, max)` follows the window (`vw`) between two limits, for gaps, padding and headline sizes
- **Rounded frames:** the outer radius = the inner radius + the bezel, so inner and outer corners stay parallel
- Full-screen layouts: `min-height: 100dvh` (with a `100vh` fallback), never `height: 100vh`, which hides content behind Safari's toolbars. A screen that must cover everything: `position: fixed; inset: 0`
- A base rotation that must survive `animation: none` goes in the standalone `rotate` property; keyframes then hold only the movement
- Decorative layers behind content: `isolation: isolate` on the block plus `z-index: -1` on the decoration, or it slides behind the block's own background. `overflow: clip` on the block stops decorations from adding a scrollbar (not `hidden`: see `position: sticky` below)
- Position decorations with px, not `%`: `top: -4%` is a percentage of the container's height, so it moves when the page gets taller. To follow the page centre, use `left: calc(50% - 360px)`
- Inputs need `font-size: 16px` minimum, or iPhone Safari zooms in on tap
- Icons: Font Awesome is sized with `font-size`, inline SVGs with `width`/`height`. An icon class used for both sets all three to the same value
- **Icons of different widths next to text** (`fa-users` vs `fa-user`): add `fa-fw` so every icon gets the same box and the text always starts in the same place
- Icon glyphs from a font have their own proportions (a wide, short battery). When icons must match each other precisely (the device status bar), draw small inline SVGs instead
- Inline SVG icons: export the shape alone from Affinity (not the artboard), keep only the `viewBox` and `<path>`, and use `fill="currentColor"` so the icon follows the text colour
- **Licences:** SF Symbols and Apple's device bezels are for Apple-platform designs only, not a website. Draw your own (the device frame is CSS). The system font stack (`-apple-system, BlinkMacSystemFont, system-ui, sans-serif`) shows SF on Apple devices legitimately
- Buttons and links styled from scratch need a reset first: `border: 0; background: transparent; padding: 0; font: inherit; color: inherit; text-align: left; text-decoration: none`. `font: inherit` already includes the font family
- **`<details>` / `<summary>` as a dropdown, no JavaScript:** hide the default triangle with `list-style: none` on the summary **and** `&::-webkit-details-marker { display: none; }` for Safari. Style the open state with `[open]` (`&[open] &__chevron { transform: rotate(180deg); }`). It doesn't close on a tap outside (that needs a small Stimulus controller)
- **Dropdown menus:** `position: relative` on the block, `position: absolute` on the menu so it floats without pushing the row taller. Near a fixed bottom navbar, open **upwards** (`bottom: calc(100% + 6px)`) rather than raising the `z-index` above the navbar
- Hiding something without moving the layout: `visibility: hidden` keeps its space, `display: none` removes it
- **Custom properties only flow down** to children. To affect a sibling, set the variable on a shared parent, for example with `body:has(.page-block)`. A component can read a value its page sets, with a fallback: `scale: var(--device-scale, 1)`
- Data from Ruby or JS to CSS: a custom property (`style="--seconds: 45"`, `element.style.setProperty("--remaining", 0.6)`), then `var()` in the stylesheet. The HTML carries the data, the CSS decides what to do with it
- A value animated with a 1s `transition` is always one second behind. Aim it at where the value will be when the transition ends (the workout fill looks one second ahead, and stops looking ahead while paused)
- Seamless looping wave: draw it twice as wide as the screen and slide it by `-50%` with a `linear` animation
- Respect `prefers-reduced-motion`: turn off transitions **and** animations inside it
- **`&` glues onto the whole parent selector.** `.feed-post__media { &__photo {} }` compiles to `.feed-post__media__photo`, which matches nothing. Elements of one block are siblings inside the block, never nested inside each other
- An inline `<svg>` with only a `viewBox` grows to fill whatever space it gets: always give icons a `width` and `height`, or they change size with their neighbours (the like thumb did, as the count changed)
- Images: `display: block` removes the small gap under them; `object-fit: cover` fills a fixed box without squashing
- **Animations that play once on arrival:** a Turbo Stream inserts a brand new element, and a CSS animation runs when an element appears. So a modifier added server-side (`like-button--popping`), or a plain `animation:` on the block (`hidden-notice` fades in), plays with no JavaScript
- **Fade and collapse before removing:** fading alone leaves a gap that snaps shut when the element is removed. For a short element of known height, also transition `max-height` (and the vertical padding) to 0 with `overflow: hidden`; the JS waits for the transition (300 ms) before `remove()`
- One animation, many directions: each piece carries its own custom properties (`--x`, `--y`) and the keyframes read them with `var()`
- `currentColor` makes an SVG's stroke and fill follow the text colour: change `color` once for a state (liked) and the whole icon follows
- Tap targets: at least 44px tall (`min-height: 44px` on icon buttons)
- Dark overlay pills behind dots keep them readable on both photos and white panels
- Numbers that change every second: `font-variant-numeric: tabular-nums` so they don't wobble
- Shadows and borders on the warm palette: `rgba($deep-forest, …)`, not black, which looks grey and dirty
- QR codes: dark modules on a pure white tile (best contrast for phone cameras); recolour the rqrcode SVG with `path { fill: $deep-forest; }`
- **z-index:** values are spread across files today (999, 1000, 1001, 1050, 9999). A named Sass scale is planned (v1.2); until then, check `git grep -n "z-index"` before adding one
- **iOS status bar blur:** iOS blurs content scrolling under the status bar unless a fixed element touches the top edge. The `.status-bar-background` strip in the layout does that on every page. Tested on iPhone 13 (installed app): it needs at least 5px of height and must be painted (`transparent` brings the blur back), but `rgba($warm-porcelain, 0.01)` is enough, so it's invisible and needs no colour per page. Don't delete the "empty" div
- **A comma list of selectors shares every declaration.** `.app-header__logo, .app-header__install { background-image: ... }` gave the logo the install shine as a solid box. One rule per job
- **Text gradients** (`background-clip: text` with a transparent fill) vanish in Windows' high-contrast mode, which drops background images: add `@media (forced-colors: active) { -webkit-text-fill-color: currentColor; }`
- **`display` on a `<dialog>` shows it even when closed.** A closed dialog is hidden by the browser's own `display: none`, and any `display` you set wins. Set layout on the open state only: `&--side[open] { display: flex; }`
- **Same trap with the `hidden` attribute:** a block with `display: flex` would beat `hidden`. Bootstrap saves us with `[hidden] { display: none !important; }`; without Bootstrap, add that rule yourself
- **`position: sticky` needs a scrolling ancestor.** `overflow: hidden` on a parent makes it a scroll container that never scrolls, so the element sticks inside it and never moves (the stage footer). `overflow: clip` clips the same way without creating a scroll container
- **A missing `;` before a nested rule** (`transition: … ease` then `&:hover {}`): Sass reads it as a nested property and swallows the next rules, with no error. When a whole block of styles vanishes, check the line above it
- **Style states from ARIA attributes** when they exist: `&[aria-selected="true"]` on a tab. The attribute the screen reader reads is the one the CSS reads, so the two can't drift apart. The selected rule comes after `:hover` (same weight, the later one wins)
- **Orphans in headlines:** `text-wrap: balance` spreads the words evenly across lines ("you." never sits alone). `text-wrap: pretty` is the lighter version for paragraphs. Older browsers ignore both
- **Turbo replaces a partial with only the locals the server passes.** Anything passed in from elsewhere is lost after the first tap. Decide a modifier inside the partial (`like-button--on-photo` from `shared_workout.photo.attached?`), or send what's needed with the request (`menu` with the visibility form)
- **Position a replaced partial from a wrapper outside it** (`feed-post__like`): the partial is swapped, the wrapper and its position stay

## Stimulus: reusable controllers

- **`flash`** dismisses an element: after `data-flash-timeout-value` ms (0 = never), it adds the class passed in `data-flash-dismissing-class`, waits 300 ms, then removes the element. Used by `.flash` (`flash--dismissing`) and `.hidden-notice` (`hidden-notice--dismissing`, 6000 ms). The class is **required**: with the classes API, reading a class the HTML didn't pass throws an error
- **`swipe-dots`** marks the current panel's dot, with the `active` class passed in
- **`clock`** writes the local time (`9:41` style, `Intl.DateTimeFormat`) into its `time` target and refreshes it. Used by the device frame's status bar
- **`install`** hides its element when SKIPO runs as an installed app (`display-mode: standalone`, `navigator.standalone`) or after `appinstalled`. On tap, it shows Chrome's saved offer (`window.skipoInstallPrompt`, caught by an inline script in the layout's head, because Chrome fires it once, early, before modules load). With no offer, it shows the steps for the visitor's OS (`iphone` / `android` targets, by user agent) and dispatches `install:guide`, which opens the `sheet`. **`sheet`** has an optional `frame` target (`hasFrameTarget`), so it works without a Turbo frame. `closeOnBackdrop` closes only when the click lands **outside** the dialog's box (`getBoundingClientRect`): the backdrop and the dialog's own padding both report the dialog as the target
- **`tabs`** switches panels: `tab` and `panel` targets, `select` on each tab's click. It reads the clicked tab's `aria-controls`, sets `aria-selected` on every tab and `hidden` on every panel. Order-proof (it matches by id, not position). Used in the stage's side panel

## Colours

| Variable | Hex | Use |
|---|---|---|
| `$deep-forest` | #25483E | Main text, selected states, secondary buttons, Jump phase fill, the hidden notice, the QR code, the pinned action button |
| `$warm-porcelain` | #F7F5EF | Page background, text on Forest |
| `$warm-orange` | #F27C45 | Primary actions, progress, active difficulty, the arrow circle on the pinned action button |
| `$golden-yellow` | #F4CF45 | Fundamentals (always included), Rest phase fill, rest blocks, Undo on Forest |
| `$dusty-lilac` | #AAA3AB | Surfaces, borders, tracks. **Never for text** (2.3:1 on Porcelain) |
| `$smoky-mauve` | #6B636D | Secondary text, inactive tabs, "Only me" (5.3:1 on Porcelain) |
| `$deep-brick` | #A6382B | **Errors only**: invalid field borders and error messages (6:1 on Porcelain). Always paired with an icon or text, never colour alone |
| `$mist` | #E4E0E5 | Secondary text on Forest (hero labels, description), the desktop stage background, the tab track, the side panel's close button, the "before" card |

Forest text on Orange only at 18.66px bold or larger (3.7:1, large text only).

Active workout phase tones (set as custom properties on `.workout-session`): Get Ready and Cooldown porcelain over #E9E4D8, Jump #4B6F64 over Forest, Rest #FBEBB0 over yellow.

## Layout variables (`config/_layout.scss`)

- `$screen-max-width`, `$screen-gutter`: used by `.screen` and the header, never hardcoded
- CSS custom properties in `_base.scss` (`:root`): `--navbar-bottom`, `--navbar-height` (66px), `--action-bar-height` (56px), `--action-bar-gap` (12px, between the tab bar and the action bar). `.screen--with-action` and `.action-bar` both read them, so the bar and the page's bottom space can't drift apart

## Components

| Block | Elements | Modifiers |
|---|---|---|
| `.screen` | | `--with-nav` (room above the navbar, plus the bottom safe area), `--bleed` (no max width or gutter), `--with-action` (room for the navbar **and** a pinned action bar; switched on by `content_for :action_bar`) |
| `.button` | `__icon` (44px Warm Orange circle holding the arrow) | `--primary` (orange), `--secondary` (forest), `--text` (a quiet text button, e.g. Done), `--small`, `--block` (full width), `--action` (the pinned "go" button: Forest pill, label left, `__icon` right, height `--action-bar-height`) |
| `.pill` | `__icon`, `__dot` | `--outline` (follows the text colour, works on dark and light), `--fundamentals`, `--duration`, `--status` |
| `.app-header` | `__brand` (wraps the logo and the install button), `__logo`, `__action`, `__install` (text button with a shine: a gradient clipped to the text, `install-shine` every 8 s, a `forced-colors` fallback) | `--inverse` (porcelain on dark, porcelain and lilac shine). Partial locals: `inverse`, `signed_in` |
| `.flash-stack` | | |
| `.flash` | `__message`, `__close` | `--notice`, `--alert`, `--dismissing` (passed to the `flash` controller) |
| `.timeline` | `__item`, `__move` (link that opens the sheet), `__dot`, `__name`, `__time`, `__chevron`, `__rest` | |
| `.action-bar` | `__form` (the `button_to` form). `::before` fades the content into Porcelain 32px above the bar and stays solid down to the screen's bottom edge | |
| `.sheet` | `__grabber`, `__close`, `__header`, `__eyebrow` (small uppercase label), `__title`, `__footer` (pushed to the bottom with `margin-top: auto`) | `--side` (full height from the right, 560px, square corners; a flex column with a 22px gap when `[open]`; the close button moves to line up with the header) |
| `.tabs` | `__list` (the `role="tablist"` track: 4 equal columns on Mist), `__tab` (selected state from `[aria-selected="true"]`), `__panel` (`role="tabpanel"`, `tabindex="0"`). Driven by the `tabs` controller | |
| `.exercise-detail` | `__chips`, `__title`, `__stats`, `__stat`, `__stat-value`, `__stat-label`, `__visual`, `__section`, `__heading`, `__text` | `__stat--jump` |
| `.status-bar-background` | | |
| `.resume-banner` | `__text` | |
| `.stepper` | `__control` (the −/+ buttons), `__display` (wraps number and unit), `__value` (the big number), `__unit` ("min") | |
| `.choice-grid` | `__item` (one grid cell, wraps a hidden input and its tile) | |
| `.choice-tile` | `__input` (the hidden checkbox, sits before the tile), `__icon`, `__label`, `__lock` | `--locked`, `--wide` |
| `.level-picker` | `__input` (the hidden radio), `__stop` (the label: dot + text), `__dot`, `__text` | |
| `.coming-soon` | `__icon`, `__title` (an `h2`: the page keeps its own `h1`), `__text`. Rendered by the `shared/_coming_soon` partial (locals: `icon`, `title`, `text`). Used for empty states | |
| `.field` | `__label`, `__input`, `__hint`, `__error` (with a Font Awesome icon via `::before`). Generated by the simple_form `:field` wrapper | `--invalid` (added by simple_form when the attribute has an error) |
| `.auth` | `__blob` (`--lilac` / `--yellow`), `__back`, `__header`, `__title`, `__subtitle`, `__form`, `__options`, `__remember`, `__checkbox`, `__link`, `__action` (mix on the submit button, spacing only), `__switch` | |
| `.avatar` | `__image` (the profile photo, `object-fit: cover`). Rendered by `shared/_avatar` (local: `user`); colour from `avatar_color(user)` (`user.id % 4`) | `--orange`, `--forest`, `--mauve`, `--yellow` |
| `.move-slide` | `__blob` (`--fundamentals`, `--footwork`, `--rhythm_coordination`, `--power`, `--technical`, `--freestyle`; turned by `--blob-turn`), `__count`, `__subline`, `__list` (two columns, filled downwards; rows from `--rows`), `__item`, `__number`, `__name`, `__time` (under the name), `__more`. Fills its parent's height. Data from the `MoveSlide` presenter (`app/presenters`). Rendered by `shared/_move_slide` (locals: `workout`, `seed`) | `--timed` (times shown) |
| `.like-button` | A pill (padding and icon size as Sass variables at the top of the file; the burst is centred from them). `__icon` (22px thumb), `__count`, `__burst`, `__dot` (direction from `--x` / `--y`). Rendered by `shared_workouts/_like_button` (locals: `shared_workout`, optional `popping`) | `--liked`, `--popping` (pop, tilt and dot burst on arrival), `--on-photo` (dark translucent, decided inside the partial so it survives Turbo replaces) |
| `.post-visibility` | The `<details>` dropdown, `id` from `dom_id(shared_workout, :visibility)`. `__trigger` (the `summary`: outlined, 11px like the pills), `__icon` (`fa-users` / `fa-user`, `fa-fw`), `__label` ("On feed" / "Only me"), `__chevron` (rotates when `[open]`), `__menu` (opens upwards; downwards in `--menu`), `__option` (`--current`: the ticked one, a `span`), `__option-form` (the `button_to` form), `__check`. Rendered by `shared_workouts/_post_visibility` (locals: `shared_workout`, optional `menu`), on Progress rows and your own feed posts | `--hidden` (Mauve, "Only me"), `--menu` (the trigger is a ⋯ in a 44px circle; used in the feed post header) |
| `.hidden-notice` | `__icon`, `__content`, `__text`, `__hint`, `__form`, `__undo` (yellow, underlined, 44px target). Same `id` as the feed post it replaces (`dom_id(shared_workout)`). `role="status"`. Fades in on arrival; the `flash` controller fades and collapses it after 6 s. Rendered by `shared_workouts/_hidden_notice` | `--dismissing` (opacity, `max-height` and padding to 0) |
| `.device-frame` | A CSS-drawn iPhone 18 Pro around an iframe. Measurements as Sass variables at the top of the file (screen 402×874, radius 62, bezel 11, status bar 62, island 95×36.67). `__screen` (the rounded screen, a flex column), `__status-bar` (3-column grid: time, island, icons; `aria-hidden`), `__time` (system font, `clock` controller), `__island`, `__icons` (inline SVG signal, Wi-Fi, battery), `__icon`, `__app` (the iframe, fills the rest). `box-sizing: content-box` so the bezel sits outside the screen. Reads `--device-scale` from its page (`scale` + negative `margin-bottom`). Rendered by `shared/_device_frame` (local: `src`) | |
| `.install-guide` | `__title`. The iPhone guide inside the install sheet. Rendered by `shared/_install` (locals: `label`, `button_class`), which holds the button and the `sheet` dialog, wired with `data-controller="install sheet"` | |
| `.range-switch` | `__option` | `__option--active` |
| `.liquid-navbar` | `__bar` (the glass pill), `__link` (one tab: icon above label), `__icon` (Font Awesome, or the S symbol SVG on Train), `__label` | `__link--active` |

## Page blocks

| Block | Page |
|---|---|
| `.landing` (`__blob` with `--lilac` / `--yellow`, `__hero`, `__title`, `__tagline`, `__actions`, `__install` (the install hint)) | Logged-out home (hides the header via `content_for :hide_header`, full width via `content_for :bleed`) |
| `.stage` (`__blob` (`--mist`, `--yellow`, positioned from the page centre, slow `stage-blob-*` morph and drift), `__intro`, `__brand`, `__title` (fluid with `clamp`, `text-wrap: balance`), `__text`, `__demo`, `__demo-label`, `__demo-login`, `__device`, `__aside`, `__qr` (white tile, rqrcode SVG), `__heading`, `__platforms` (two `install-steps` side by side), `__footer` (sticky, full bleed via a negative `--stage-gutter` margin), `__byline`, `__links`, `__link` (tint on hover and focus), `__about` (mix on the "Behind the app" button)). `--stage-gutter` holds the side padding once. Three columns (intro, phone, aside) over a footer row (`1fr auto`, rows gap 24px); below 1280px wide, two columns with `grid-template-areas` (intro and a compact aside on the left, the phone spanning both rows on the right, the footer across the bottom). Sets `--device-scale` by window height (1, 0.85, 0.74, 0.7): each step fits the **bottom** of its range, (height − 116px) ÷ 896px. `overflow: clip`, so the footer can stick. Hosts the `sheet` controller for the side panel | Desktop stage (`/stage`, its own `stage` layout: no header, navbar or flash). Large screens with a mouse are sent here by a script in `application.html.erb`'s head, unless already inside the iframe |
| `.about` (`__text`, `__heading` (small uppercase label), `__list`, `__card` (`--before`: Mist, `--now`: Forest outline), `__card-title`, `__card-text`, `__compare` (two cards side by side), `__points`, `__chips`, `__chip`). Sits on each `tabs__panel` as a mix: a flex column with an 18px gap | Desktop stage: the content of the "Behind the app" panel |
| `.workout-builder` (`__header`, `__title`, `__subtitle`, `__form`, `__section`, `__section-title`, `__note`) | Train form |
| `.generated-workout` (`__hero`, `__blob`, `__chips`, `__title`, `__stats`, `__stat`, `__stat-value` (`--level`), `__stat-number`, `__stat-unit`, `__stat-label`, `__description`, `__exercises`) | Generated workout |
| `.workout-state` | Generating and generation failed |
| `.workout-session` (`__fill`, `__wave`, `__controls`, `__control`, `__progress`, `__dots`, `__dot` (`--done`, `--current`), `__count`, `__main`, `__phase`, `__seconds`, `__next`, `__name`) with phase modifiers `--ready`, `--jump`, `--rest`, `--cooldown` set by the timer | Active workout (hides the header and navbar) |
| `.workout-complete` (`__backdrop` (Forest dim), `__confetti` (its own canvas, between the backdrop and the card), `__card` (`--compose` for the share step), `__label`, `__result`, `__number`, `__unit`, `__title`, `__message`, `__actions`, `__note`, `__back`, `__heading`, `__subheading`, `__form`, `__field`, `__field-label`, `__optional`, `__input` (16px font), `__photo` (dashed tile, holds the preview), `__file` (visually hidden), __preview` (72×48), `__demo-notice` (replaces the photo field on the demo account)), modifier `--stopped` | Workout complete and the share card (overlay at z-index 1001, above the navbar). Stimulus: `celebrate` (confetti), `share-flow` (summary ↔ compose), `photo-preview` (`URL.createObjectURL`) |
| `.workout-summary` (`__title`, `__metadata`) | Old finished-session summary, replaced by `.workout-complete` |
| `.progress-page` (`__title`, `__heading`) | Progress (`workout_sessions#index`) |
| `.training` (`__tiles`, `__tile`, `__tile-label`, `__tile-value`, `__mix-label`, `__mix` (aria-hidden), `__mix-segment` with one modifier per focus key, e.g. `--footwork`, `--fundamentals_only`, width from `--value`, `__legend`, `__legend-item`) | Progress: How you train |
| `.history` (`__item`, `__top`, `__heading`, `__date`, `__title`, `__duration`, `__stopped`, `__stopped-icon`, `__moves`, `__bottom` (flex, space-between: pills left, visibility dropdown right), `__pills`). Rows run edge to edge: the block cancels the `.screen` gutter and each row adds it back | Progress: History |
| `.activity` (`__summary`, `__week`, `__label`, `__week-value`, `__week-detail`, `__total`, `__total-value`, `__swipe`, `__panels`, `__panel`, `__bars`, `__bar` (`--empty`, `--current`), `__calendar`, `__day` (`--empty`, `--current`, `--future`), `__axis`, `__tick`, `__dots`, `__dot` (`--active`)) | Progress: the activity card, bars and calendar panels with the swipe |
| `.feed-page` (`__title`, `__posts`: grey `$mist` background, the 8px gap between posts shows as the band, full width via a negative gutter margin) | Feed |
| `.feed-post` (`id` from `dom_id(shared_workout)`; `__header`, `__author`, `__name`, `__time`, `__heading`, `__title`, `__duration`, `__caption`, `__media` (340px, full width, position: relative), `__photo`, `__carousel`, `__panels`, `__panel`, `__dots`, `__dot` (`--active`), `__pills`, `__like` (wraps the like partial, absolute bottom right of `__media`, so its position survives Turbo replaces)) | Feed: one post. The carousel reuses the `swipe-dots` Stimulus controller with its `active` class passed in |
