# Deployment Guide — Cognera TKA Scoring Fix

## What this release does

This release changes TKA answer persistence and scoring. It does not activate IRT. Apply SQL migrations before deploying the changed frontend/admin files.

## 0. Required backup

1. Export/backup the production Supabase database.
2. Keep a copy of the currently deployed `app.html` and `admin.html`.
3. Prefer applying and testing on a staging Supabase project first.

## 1. Preflight

Run `SUPABASE-SCORING-AUDIT.sql` in Supabase SQL Editor. Confirm the live schema still matches the supplied audit:

- `public.tka_token_attempts` contains `id`, `tryout_id`, `participant_name`, `school`, `started_at`, `submitted_at`, `answers`, `score`, `correct_count`, `question_count`, `status`.
- `public.questions` contains `id`, `tryout_id`, `active`, `kind`, `options`, `answer`, `correct_answer`.
- `public.tryouts` contains `id`, `title`, `minutes`.
- Existing start and validate functions use `active = true` and `kind = 'tryout'`.

If any item differs, stop and adapt the migration against the live schema rather than guessing.

## 2. Apply scoring/autosave migration

Run this file first:

`supabase/migrations/20261214_tka_scoring_autosave_fix.sql`

It adds the breakdown columns and creates/replaces:
- `tka_normalize_tka_token_answers(text,jsonb)` (internal helper; no client execute grant)
- `save_tka_token_answers(uuid,jsonb)`
- `get_tka_token_attempt_state(uuid)`
- `submit_tka_token_attempt(uuid,jsonb)`

The migration leaves token creation, token validation, and attempt start functions untouched.

## 3. Apply IRT storage migration (optional but recommended for schema readiness)

Run:

`supabase/migrations/20261214_tka_irt_calibration_schema.sql`

This adds storage tables and statuses only. It does not calibrate anything or enable IRT result display. If you are not ready to create IRT metadata tables, this step can be deferred.

## 4. Deploy frontend/admin

Deploy the updated files from the ZIP while retaining the other existing site assets:
- `app.html`
- `admin.html`

Do not deploy a partial folder that removes existing images, logos, fonts, or other assets. The ZIP contains the complete source tree.

## 5. Post-migration checks

Run `SUPABASE-TKA-POST-DEPLOY-VERIFICATION.sql` and confirm:
- The four new attempt breakdown columns exist.
- The three RPCs are installed as `SECURITY DEFINER`.
- All question counts use the active `kind = 'tryout'` filter.
- Calibration item statuses remain `insufficient_data` unless a real calibration was run.

## 6. Manual staging test

Use a new test token and test attempt; do not reuse production participant data.

1. Start a TKA tryout.
2. Answer one single-choice question and wait for the status “Semua jawaban tersimpan di server.”
3. Answer a PGK question with two selections; wait for autosave.
4. Navigate between questions and confirm answers remain selected.
5. Submit manually.
6. Compare participant result with Admin → Token TKA: score, correct, wrong, blank, answered, total.
7. Test PGK exact set, partial set, and extra selection.
8. Test empty submission.
9. Confirm second submit is rejected.
10. Confirm autosave after submit is rejected.
11. Test a disconnected network: local draft should remain and server save status should show an error; reconnect and verify the latest snapshot can be saved before submit.
12. Test browser termination/recovery only on staging. A normal visibility/fullscreen violation may submit the attempt under the existing exam policy.

## 7. Data handling

Old attempts are not recalculated by this migration. Existing `score` and `correct_count` values remain historical values and may have been produced by the previous scoring logic. Do not treat old scores as verified until their stored answer payloads are independently re-scored.

Attempts with empty or partial `answers` are not reconstructed by this migration. Do not invent missing responses.

## 8. IRT activation gate

Do not label scores as IRT after applying the metadata migration. Calibration, item fit, convergence, theta estimation, and scale transformation are not implemented in this release. The current response data (21 submitted attempts, 9 with answers, 13 answer entries) is insufficient for empirical calibration.

## 9. Rollback

- Restore the previous frontend/admin files if UI issues occur.
- The scoring migration is additive for columns and creates helper RPCs. It replaces `submit_tka_token_attempt`; to roll that function back, restore the exact previous definition from the database backup/audit output. Do not drop the new columns while the new admin page selects them.
- The IRT schema migration can be deferred. If already applied, do not drop its tables without confirming no calibration records were written.

Never run a destructive rollback against production without a fresh backup and review.
