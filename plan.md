# Water App Implementation Plan

## 1. Product Review

The updated PRD is substantially stronger. It now:

- Focuses on reducing reminder ignoring through escalating alerts.
- Uses one-tap hydration completion to reduce logging friction.
- Accounts for Android and iOS platform restrictions.
- Limits the MVP to the features needed to deliver a reliable hydration habit.

The core flow is:

1. Set wake time, sleep time, and reminder frequency.
2. Deliver scheduled reminders only while awake.
3. Use sound for the first reminder and sound with vibration after snoozing.
4. Allow one-tap "Drank Water" completion without opening the app.
5. Update progress and schedule the next reminder.

## 2. Decisions to Resolve Before Coding

### Daily Goal

- Allow a configurable daily event goal.
- Use 8 hydration events as the default.
- Keep the MVP event-based instead of requiring volume entry.
- Defer ounces, milliliters, and HealthKit hydration quantities.

### Post-Third-Snooze Behavior

- Preserve both supported behaviors in settings.
- Default to **Continue every 5 minutes**.
- Add a safety rule to stop at sleep time.
- Consider a configurable maximum active period after the third snooze.

### Custom Interval

- Restrict MVP custom intervals to 30–240 minutes.
- Use 30-minute increments.
- Prevent intervals that conflict with wake/sleep boundaries.

### Streak Definition

- A streak continues only when the configured daily goal is met.
- Midnight and timezone boundaries determine the day.
- A missed day resets the streak.
- Store enough data to recalculate streaks after timezone changes or device restores.

### Notification Completion Reliability

- "Drank Water" must work from:
  - The lock screen
  - Notification center
  - An app-terminated state
- iOS does not guarantee a custom full-screen lock-screen takeover.
- The notification action must be idempotent because platform delivery may repeat.

## 3. MVP Scope

Build:

- First-run setup
- Wake/sleep schedule
- Preset and custom intervals
- Local notifications
- Three reminder levels
- Five-minute snooze
- Lock-screen "Drank Water" action
- Post-third-snooze setting
- Daily progress ring
- Current and longest streak
- Daily, weekly, and monthly statistics
- Ripple reminder screen
- Android and iOS support
- Reduced-motion and dark-mode behavior
- Large-text and screen-reader support

Defer:

- Smart themes
- Gamification
- Widgets
- Apple Health or Google Fit
- Wearables
- Weather/location awareness
- Premium integrations
- Cloud synchronization

## 4. Reminder State Model

Use an explicit state machine:

```text
Scheduled
  -> Delivered Level 1
  -> Snoozed
  -> Delivered Level 2
  -> Snoozed
  -> Delivered Level 3
  -> Completed or Repeated Snooze
```

The “Drank Water” action must atomically:

1. Record the completion event.
2. Cancel the active reminder chain.
3. Update progress.
4. Recalculate the streak.
5. Schedule the next reminder.

Persisted state should include:

- Next scheduled reminder
- Current escalation level
- Snooze status
- Active reminder ID
- Completion history
- Schedule and user preferences
- App and database schema versions

## 5. Recommended Architecture

- **Framework:** Flutter
- **State management:** Riverpod or Bloc
- **Persistence:** SQLite or Drift
- **Scheduling:** Platform notification APIs plus a local schedule engine
- **Android background work:** Broadcast receivers and reboot restoration
- **iOS background actions:** Notification category handlers
- **Logging:** Structured local logs plus opt-in crash reporting

The app should use a local-first model. Scheduling and completion must remain reliable when the app is closed or the network is unavailable.

## 6. Implementation Sequence

### Phase 1: Foundation

- Create the Flutter project and Android/iOS targets.
- Add navigation, theme, and responsive layouts.
- Define models for hydration events, schedule settings, progress, and streaks.
- Implement local persistence and migrations.
- Create timezone fixtures and schedule test cases.

### Phase 2: Scheduling Engine

- Implement interval scheduling between wake and sleep times.
- Clamp cross-sleep reminders to wake time.
- Recalculate schedules after completion and snooze.
- Prevent duplicate reminders.
- Restore pending schedules after app restart and device reboot.
- Test DST and timezone changes.

### Phase 3: Android

- Implement exact alarms or the most reliable supported scheduling API.
- Add notification channels.
- Implement rich notification actions.
- Implement vibration and escalation audio.
- Add full-screen alerts where Android permits.
- Handle battery optimization restrictions.
- Restore schedules after reboot.
- Test behavior across Android versions and major manufacturers.

### Phase 4: iOS

- Register actionable notification categories.
- Implement "Drank Water" and "Snooze" actions.
- Handle notification actions when the app is closed or in the background.
- Present the in-app ripple screen after notification interaction.
- Use only notification capabilities permitted by Apple.
- Add high-priority notification fallbacks.
- Test notification behavior across lock screen, notification center, and app states.

### Phase 5: Product UI

- First-run setup
- Dashboard with hydration progress ring
- Next-reminder countdown
- Settings
- Daily, weekly, and monthly statistics
- In-app reminder screen
- Notification permission explanations
- Accessibility and dark mode

### Phase 6: Testing and Release

- Unit-test scheduling and state transitions.
- Test app termination and device reboot.
- Test timezone and DST transitions.
- Test denied notification permissions.
- Test all snooze and escalation paths.
- Test Android and iOS lock-screen actions.
- Add privacy disclosures and notification explanations.
- Prepare store screenshots and descriptions.
- Begin internal TestFlight and Android closed testing.

## 7. Scheduling Rules

### Normal Scheduling

- Generate reminders only inside the awake period.
- Recalculate based on the current configured interval.
- Schedule from wake time through the interval before sleep time.
- If a reminder would occur during sleep, move it to wake time.

### Sleep and Wake Behavior

- Cancel or suppress active snoozes at sleep time.
- Do not deliver reminders during sleep.
- Resume with the configured interval after wake time.
- Define whether wake-time delivery resets or advances the interval; for MVP, deliver once at wake time and resume normally afterward.

### Completion

- Completing the reminder cancels its notification chain.
- A completion immediately starts a new full interval.
- A second copy of the completion action must not create duplicate events.

## 8. Acceptance Criteria

- Setup takes less than 30 seconds.
- No reminder is delivered during sleep hours.
- Cross-sleep reminders are delivered once at wake time.
- A snooze creates a reminder exactly five minutes later.
- On Android, each reminder requests a screen wake and a full-screen ripple
  with "Drank Water" and "Snooze", subject to system permission and restrictions.
- The first reminder plays sound.
- The second and third reminders play sound and vibrate.
- "Drank Water" records an event and ends escalation without requiring app launch.
- Reopening the app restores the correct schedule.
- Rebooting restores the schedule.
- Progress and streak calculations survive app restart.
- Android and iOS handle notification actions when the app is closed.
- Repeated reminders stop immediately after completion.
- Reduced-motion mode disables ripple and fade animation.
- The app remains usable with large text and screen readers.
- Notification permission denial has a clear explanation and recovery path.

## 9. Suggested Timeline

| Phase | Target |
|---|---|
| Foundation and models | Week 1 |
| Scheduling engine | Week 1 |
| Android notifications | Week 2 |
| iOS notification actions | Week 3 |
| Cross-platform dashboard and reminder UI | Week 3 |
| Statistics, streaks, and accessibility | Week 4 |
| Device testing and store preparation | Week 5 |
| Store review and final fixes | Week 6 |

A realistic MVP estimate is **five to six weeks for one experienced Flutter developer**.

## 10. Key Risks

- iOS actionable notifications vary between lock screen, notification center, and terminated-app states.
- Android exact alarms and battery restrictions vary across OS versions and manufacturers.
- Escalating every five minutes may cause notification fatigue or store-policy concerns.
- A schedule that continues beyond sleep can create missed or duplicate notifications.
- Direct notification completion must remain idempotent.
- The store experience must not imply capabilities Apple does not permit.

## 11. Success Metrics

- Daily Active Users
- Reminder completion rate
- 7-day retention
- 30-day retention
- Average daily hydration goal completion percentage
- Average streak length
- Longest streak

## 12. Recommended Product Defaults

- Daily event goal: 8
- Reminder interval: 2 hours
- First reminder: Wake time
- Snooze duration: 5 minutes
- Post-third-snooze behavior: Continue every 5 minutes
- Stop active escalation: At sleep time
- MVP monetization: Free core experience

The product is ready for implementation once the remaining defaults are confirmed and custom interval validation is specified.
