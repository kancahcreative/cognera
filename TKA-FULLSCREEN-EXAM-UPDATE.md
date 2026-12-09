# Cognera — TKA Fullscreen CBT Update

## UI and behavior
- The TKA token exam renders as a dedicated fullscreen interface without the normal Cognera sidebar, topbar, or tab navigation.
- Desktop uses a left question workspace and a sticky right-side question navigator (approximately 75:25).
- The navigator uses a compact 9-column desktop grid, status colors, and a scrollable region for long tests.
- The status summary shows answered, unanswered, and marked-for-review totals.
- Mobile navigation is collapsed by default and can be opened or closed from its panel toggle.
- The question workspace avoids a large dashboard-style card and keeps answer options touch-friendly.
- The existing Cognera logo asset (`assets/cognera.png`) is retained.

## Timer and submission
- Countdown uses the backend `started_at` returned by the existing start RPC when available and the session/tryout duration.
- Low-time warning appears for the final five minutes.
- The existing `submit_tka_token_attempt(p_attempt_id, p_answers)` RPC is retained for manual and automatic submission.
- Manual submission has a confirmation dialog with the unanswered count.
- Submission guards prevent duplicate requests. A failed request keeps the active session available for retry.

## Deployment
Replace `app.html` with the revised file. Keep `assets/cognera.png` at the same relative path. No SQL migration is required for these frontend changes.

## Verification
See `COGNERA-REVISION-REPORT.md` for static checks and integration-test limitations. Supabase live and browser end-to-end tests have not been completed.
