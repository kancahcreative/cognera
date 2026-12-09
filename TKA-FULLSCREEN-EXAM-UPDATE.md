# Cognera — TKA Full-screen Exam Update

## Changes
- Removed the desktop sidebar toggle from the standard application header to prevent accidental desktop grid collapse; the desktop sidebar remains stable.
- The TKA token-based exam runner now mounts a dedicated full-screen exam interface instead of the regular application shell. The left website sidebar, top navigation and dashboard layout are not rendered during the exam.
- Added a persistent countdown timer with a low-time warning and automatic submission attempt at zero.
- Added question-by-question navigation, answer status indicators, unanswered/answered counters, a marked-for-review state, and a submission confirmation showing unanswered count.
- Added responsive behavior for smaller screens; the question navigator can be collapsed on mobile.
- Existing TKA RPC names and answer payload shape are retained.

## Deployment
Replace the hosted `app.html` with the `app.html` in this archive. No SQL migration is required for these UI changes.

## Verification
The main inline JavaScript passes `node --check`. Please test with a valid TKA token in staging before publishing to production.
