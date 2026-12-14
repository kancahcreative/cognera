# Cognera TKA Scoring & IRT Readiness — Implementation Report

Date: 14 December 2026

## Executive summary

This revision implements the parts that can be grounded in the supplied source and database audit:

- Participant answer keys are no longer selected into the TKA question payload sent to the browser.
- TKA answers are normalized and validated before autosave/submit.
- A server-side autosave RPC stores the full canonical answer snapshot while an attempt is `in_progress`.
- The browser serializes autosave requests, keeps a local draft, flushes pending writes before manual/timer/violation submit, and can recover an attempt that remains `in_progress` after an unexpected browser termination.
- The server-side submit RPC now scores single-choice and MCMA exact-set items and records correct, wrong, blank, answered, and total counts.
- The question denominator is explicitly `active = true AND kind = 'tryout'`, matching the audited start and validate logic.
- The admin token report displays the answer breakdown.
- IRT storage schema is provided, but IRT calibration and ability estimation are deliberately NOT activated.

## Root causes confirmed from the supplied evidence

1. The supplied `submit_tka_token_attempt` compared scalar text directly to `correct_answer`. It did not map old numeric option indexes to labels and could not score PGK array answers.
2. The submit RPC counted all active questions, while the supplied audit described start and validate as counting only active `kind = 'tryout'` questions.
3. The participant browser held answers in `TKA_ACTIVE_SESSION.answers` until submit; no autosave RPC was called in the supplied source.
4. The participant question loader selected `answer` and `correct_answer`, exposing answer-key fields to the participant browser even though scoring is intended to be server-side.
5. The database evidence shows 21 submitted attempts but only 9 with non-empty answers and 13 answer entries. Historical causes cannot be proven from the current source alone.

## Files changed

- `app.html`
  - Removed `answer` and `correct_answer` from the participant question select.
  - Added a browser-side draft key for the active attempt.
  - Added autosave debounce and serialized flush logic.
  - Added recovery for an attempt still marked `in_progress`.
  - Added save status feedback.
  - Submit paths flush pending autosave before calling the submit RPC.
  - Invalid answer formats now throw rather than silently becoming a blank/valid choice.
- `admin.html`
  - Added correct, wrong, blank, answered, and total columns to the token attempt report and CSV export.
- `supabase/migrations/20261214_tka_scoring_autosave_fix.sql`
  - Adds answer-breakdown columns.
  - Adds canonical answer normalization, autosave, and in-progress recovery RPCs.
  - Replaces `submit_tka_token_attempt` with server-side PG/PGK exact-set scoring.
- `supabase/migrations/20261214_tka_irt_calibration_schema.sql`
  - Adds versioned calibration-run, item-parameter, and ability-estimate storage.
  - Keeps all item parameters null and calibration status `insufficient_data` until empirical calibration is performed.
- `tests/tka-scoring.test.cjs`
  - Covers answer normalization, invalid payload rejection, answer-key non-disclosure, autosave wiring, and migration invariants.
- `SUPABASE-TKA-POST-DEPLOY-VERIFICATION.sql`
  - Read-only post-deployment checks.

## Scoring contract

### Single-choice PG

- Numeric index values 0–4 are normalized to A–E.
- Letter labels A–E are accepted case-insensitively.
- The server validates the label against the actual option count.
- The key uses `correct_answer` when it is a single letter; otherwise a valid `answer` index is mapped to a letter.

### Multiple-choice multiple-answer (MCMA / PGK)

- The participant payload is an array.
- Numeric indexes and letter labels are normalized to labels.
- Duplicate selections are removed and labels sorted.
- The answer is correct only when the selected set exactly equals the comma/semicolon-delimited `correct_answer` set.
- Partial and extra selections are wrong; no partial credit is inferred.

### Short text

The normalizer accepts a trimmed string only for `options.type = short_text`. Scoring is case-insensitive exact text against `correct_answer`. This is not a fuzzy or rubric-based scorer. It is not claimed to support open-ended constructed response.

### Counts

For each submitted attempt:

`correct_count + wrong_count + blank_count = question_count`

`answered_count = correct_count + wrong_count`

The raw percentage is `correct_count / question_count * 100`. This is not an IRT score.

## Autosave and recovery behavior

- Each answer change updates local browser storage immediately.
- Server autosave is debounced by 450 ms.
- Only one autosave request is in flight at a time; newer changes are flushed after the current request.
- Manual, timer, and violation submit wait for pending autosave to finish.
- If a browser crashes or is terminated before the violation handler completes, the next visit can query the stored attempt state and restore a still-`in_progress` attempt. A normal page/tab visibility violation still follows the existing policy and attempts to submit/lock the attempt.
- The attempt UUID is used as a bearer capability because the existing anonymous token flow does not attach a participant auth user ID to the attempt. Keep it private. This migration does not add a separate participant identity/session secret.

## IRT status — NOT ACTIVE

The supplied production evidence is not sufficient for calibration: 21 attempts are submitted, only 9 contain answers, and the total answer entries are 13. The source does not provide a validated PGK category response contract or a calibration runtime.

The IRT migration adds storage only:
- calibration run metadata;
- item parameter records;
- participant ability estimate records;
- status and diagnostic fields.

It does not estimate `a`, `b`, or `c`; does not run 2PL/3PL/GPCM/GRM calibration; does not calculate EAP/MLE theta; and does not transform theta to a reporting scale. No parameter values are fabricated. `irt_status` remains `not_calibrated` in scoring results.

Before activating IRT, Cognera still needs:
1. A materially larger, valid participant-by-item response matrix with representative participants.
2. A documented policy for MCMA scoring and a separately specified PGK category format if that item type is used.
3. A psychometric calibration runtime (for example, a controlled R/Python service) with a selected model, convergence checks, standard errors, and item-fit diagnostics.
4. An approved reference population and explicit theta-to-score scale definition.
5. A versioned server-side process that writes only reviewed, converged parameters and ability estimates.

## Verification actually run in this workspace

- `node --test tests/tka-scoring.test.cjs`: run before packaging; see final test result in the handoff message.
- Inline JavaScript syntax parse for `app.html` and `admin.html`: run before packaging.
- ZIP integrity: run before packaging.

Not run here:
- SQL migration execution against Supabase (no database connection/credentials were supplied).
- Live RLS/permission verification.
- Browser-to-Supabase integration tests.
- Actual IRT calibration or theta estimation.

## Important deployment caveat

The original ZIP omits the historical base migrations and full definitions of `start_tka_token_attempt`, `validate_tka_token`, and `admin_create_tka_token`. This revision does not replace those functions. The new scoring migration is based on the schema and submit RPC definition shared in the conversation. Apply to staging first, compare function owners/grants/RLS, and run the read-only verification script before production.
