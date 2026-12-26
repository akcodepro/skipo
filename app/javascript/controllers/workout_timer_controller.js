import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="workout-timer"
export default class extends Controller {
  static targets = [
    "exercise",
    "seconds",
    "phase",
    "progressText",
    "dot",
    "form",
    "status",
    "actualDuration",
    "stopButton",
    "pauseButton",
    "saveNotice"
  ]

  static values = { exercises: Array, sessionId: Number }

  static READY_SECONDS = 5

  static STALE_AFTER_MS = 2 * 60 * 1000 // away longer than this: restore paused

  static LABELS = {
    ready: "Get ready!",
    work: "Jump!",
    rest: "Rest",
    done: "Workout complete!",
    cooldown: "Cooldown",
    cooldownMessage: "Nice work. Breathe it out.",
    stopped: "Workout stopped"
  }

  connect() {
    if (this.readPending()) {
      this.retry()
      return
    }

    if (!this.restoreState()) {
      this.index = 0
      this.phase = "ready"
      this.phaseEndsAt = Date.now() + this.constructor.READY_SECONDS * 1000
      this.workoutStartsAt = this.phaseEndsAt
      this.pausedAt = null
    }

    this.render()

    if (this.pausedAt === null) {
      this.interval = setInterval(() => this.tick(), 1000)
    } else {
      this.updatePauseButton(true)   // restored paused: the button must say Resume
    }
  }

  disconnect() {
    clearInterval(this.interval)
  }

  tick() {
    while (this.secondsLeft() <= 0 && this.phase !== "done") {
      this.advance()
    }

    this.render()

    this.saveState()
  }

  advance() {
    if (this.phase === "ready") {
      this.phase = "work"
      this.phaseEndsAt += this.currentExercise().work * 1000
    } else if (this.phase === "work") {
      this.phase = "rest"
      this.phaseEndsAt += this.currentExercise().rest * 1000
    } else if (this.phase === "rest") {
      this.index += 1

      if (this.index >= this.exercisesValue.length) {
        clearInterval(this.interval)
        this.phase = "done"
        this.hideControls()
        this.finish("completed")
        return
      }

      this.phase = "work"
      this.phaseEndsAt += this.currentExercise().work * 1000
    }
  }

  secondsLeft() {
    return Math.ceil((this.phaseEndsAt - this.now()) / 1000)
  }

  phaseDuration() {
    if (this.phase === "ready") {
      return this.constructor.READY_SECONDS
    }

    if (this.phase === "work") {
      return this.currentExercise().work
    }

    if (this.phase === "rest") {
      return this.currentExercise().rest
    }

    return 0
  }

  currentExercise() {
    return this.exercisesValue[this.index]
  }

  nextExercise() {
    return this.exercisesValue[this.index + 1] ?? null
  }

  isCooldown() {
    return (
      this.phase === "rest" &&
      this.index === this.exercisesValue.length - 1
    )
  }

  exerciseText() {
    if (this.isCooldown()) {
      return this.constructor.LABELS.cooldownMessage
    }

    if (this.phase === "rest") {
      return this.nextExercise().name
    }

    return this.currentExercise().name
  }

  render() {
    if (this.phase === "done") {
      this.exerciseTarget.textContent = this.constructor.LABELS.done
      this.phaseTarget.textContent = ""
      this.secondsTarget.textContent = "0"
      this.progressTextTarget.textContent = ""
      return
    }

    this.updatePhaseClass()
    this.updateDots()

    const displayIndex = this.displayIndex()

    this.progressTextTarget.textContent =
      `${displayIndex + 1} / ${this.exercisesValue.length}`

    this.exerciseTarget.textContent = this.exerciseText()

    if (this.isCooldown()) {
      this.phaseTarget.textContent = this.constructor.LABELS.cooldown
    } else {
      this.phaseTarget.textContent =
        this.constructor.LABELS[this.phase]
    }

    this.secondsTarget.textContent = this.secondsLeft()

    const duration = this.phaseDuration()
    const now = this.now()
    const lookAhead = this.pausedAt !== null ? 0 : 1000

    const remaining = duration > 0
      ? Math.max(0, (this.phaseEndsAt - (now + lookAhead)) / (duration * 1000))
      : 0

    this.element.style.setProperty("--remaining", remaining)
  }

  updatePhaseClass() {
    const phaseClasses = [
      "workout-session--ready",
      "workout-session--jump",
      "workout-session--rest",
      "workout-session--cooldown"
    ]

    this.element.classList.remove(...phaseClasses)

    let phaseClass

    if (this.isCooldown()) {
      phaseClass = "workout-session--cooldown"
    } else if (this.phase === "work") {
      phaseClass = "workout-session--jump"
    } else {
      phaseClass = `workout-session--${this.phase}`
    }

    this.element.classList.add(phaseClass)
  }

  updateDots() {
    const currentIndex = this.displayIndex()

    this.dotTargets.forEach((dot, index) => {
      dot.classList.toggle(
        "workout-session__dot--done",
        index < currentIndex
      )

      dot.classList.toggle(
        "workout-session__dot--current",
        index === currentIndex
      )
    })
  }

  elapsedSeconds() {
    const elapsed = Math.floor(
      (this.now() - this.workoutStartsAt) / 1000
    )

    return Math.max(0, elapsed)
  }

  finish(status) {
    this.clearState()
    const result = { status, duration: this.elapsedSeconds() }
    this.savePending(result)
    this.submit(result)
  }

  submit({ status, duration }) {
    this.statusTarget.value = status
    this.actualDurationTarget.value = duration
    this.formTarget.requestSubmit()
  }

  // Called by turbo:submit-end on the form
  saved(event) {
    if (event.detail.success) {
      this.clearPending()
      this.saveNoticeTarget.hidden = true
    } else {
      this.saveNoticeTarget.hidden = false
    }
  }

  get pendingKey() {
    return `skipo:pending-finish:${this.sessionIdValue}`
  }

  // try/catch: Safari's private browsing can refuse localStorage
  savePending(result) {
    try { localStorage.setItem(this.pendingKey, JSON.stringify(result)) } catch {}
  }

  clearPending() {
    try { localStorage.removeItem(this.pendingKey) } catch {}
  }

  stop() {
    if (
      !confirm(
        "Are you sure you want to stop? A stopped workout cannot be shared."
      )
    ) {
      return
    }

    clearInterval(this.interval)
    this.hideControls()

    this.phase = "stopped"
    this.exerciseTarget.textContent = this.constructor.LABELS.stopped
    this.phaseTarget.textContent = ""
    this.secondsTarget.textContent = "0"

    this.finish("stopped")
  }

  togglePause() {
    if (this.pausedAt !== null) {
      const pauseDuration = Date.now() - this.pausedAt

      this.phaseEndsAt += pauseDuration
      this.workoutStartsAt += pauseDuration
      this.pausedAt = null

      this.interval = setInterval(() => this.tick(), 1000)

      this.updatePauseButton(false)
    } else {
      this.pausedAt = Date.now()

      clearInterval(this.interval)

      this.updatePauseButton(true)
    }

    this.render()

    this.saveState()
  }

  updatePauseButton(paused) {
    const button = this.pauseButtonTarget
    const icon = button.querySelector("i")

    if (icon) {
      icon.classList.toggle("fa-pause", !paused)
      icon.classList.toggle("fa-play", paused)
    }

    button.setAttribute(
      "aria-label",
      paused ? "Resume workout" : "Pause workout"
    )
  }

  now() {
    return this.pausedAt ?? Date.now()
  }

  hideControls() {
    this.stopButtonTarget.hidden = true
    this.pauseButtonTarget.hidden = true
  }

  displayIndex() {
    if (this.phase === "rest" && !this.isCooldown()) {
      return this.index + 1
    }

    return this.index
  }

  retry() {
    const result = this.readPending()

    if (!result) return

    this.saveNoticeTarget.hidden = true
    this.submit(result)
  }

  readPending() {
    try {
      return JSON.parse(localStorage.getItem(this.pendingKey))
    } catch {
      return null
    }
  }

  get stateKey() {
    return `skipo:timer:${this.sessionIdValue}`
  }

  saveState() {
    if (this.phase === "done" || this.phase === "stopped") return   // over: nothing to resume
    const state = {
      index: this.index, phase: this.phase,
      phaseEndsAt: this.phaseEndsAt, workoutStartsAt: this.workoutStartsAt,
      pausedAt: this.pausedAt, savedAt: Date.now()
    }
    try { localStorage.setItem(this.stateKey, JSON.stringify(state)) } catch {}
  }

  restoreState() {
    let saved
    try { saved = JSON.parse(localStorage.getItem(this.stateKey)) } catch { return false }
    if (!saved) return false

    ;({ index: this.index, phase: this.phase, phaseEndsAt: this.phaseEndsAt, workoutStartsAt: this.workoutStartsAt, pausedAt: this.pausedAt } = saved)

    // Gone too long: freeze the clock at the moment they left
    if (this.pausedAt === null && Date.now() - saved.savedAt > this.constructor.STALE_AFTER_MS) {
      this.pausedAt = saved.savedAt
    }
    return true
  }

  clearState() {
    try { localStorage.removeItem(this.stateKey) } catch {}
  }
}
