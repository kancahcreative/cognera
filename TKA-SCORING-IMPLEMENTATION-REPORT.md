# TKA Scoring Revision — Implementation Notes (14 December 2026)

## Changes made in this source package

- `app.html`: the TKA interface still stores selected answers as zero-based indexes, but the submission payload is normalized to labels (`0 → A` … `4 → E`) before calling `submit_tka_token_attempt`. MCMA arrays are converted to sorted, deduplicated label arrays. Empty answers are omitted; malformed selections are sent as `null`, not silently converted to A.
- `app.html`: the result screen no longer presents `question_count - correct_count` as if every non-correct response were wrong. Correct, wrong, blank, and total counts are shown only when the server returns those fields. A score is explicitly labeled provisional unless the response includes `irt_status = calibrated` and a numeric `irt_score`.
- `admin.html`: the admin-side answer comparison prioritizes a valid zero-based `questions.answer` index, otherwise parses `correct_answer` labels. It supports exact-match multi-select sets and treats malformed values as unverifiable.
- `SUPABASE-SCORING-AUDIT.sql`: expanded read-only audit of schema, RPC definitions, security-definer settings, RLS policies, triggers, indexes, item type inventory, and sample item IDs.
- `tests/tka-scoring.test.cjs`: automated tests for answer normalization and exact-match MCMA behavior.
- `supabase/migrations/20261214_tka_irt_metadata_prerequisites.sql`: additive nullable IRT metadata columns. All items default to `insufficient_data`; no fabricated parameters are inserted.

## Critical source limitation

The uploaded ZIP does **not** contain the SQL definitions for:
- `start_tka_token_attempt(text,text,text)`
- `submit_tka_token_attempt(uuid,jsonb)`
- `validate_tka_token(text,text)`
- `admin_create_tka_token(...)`

It also does not contain the referenced base migrations:
- `20261208_tka_token_access.sql`
- `20261208_tka_token_flow_patch.sql`
- `20261208160000_tka_token_4char_admin_persistence.sql`

The existing setup guide refers to these files, but they are absent from the uploaded archive. The active Supabase database is not connected in this workspace. Consequently, the authoritative server-side scoring RPC cannot be safely rewritten or verified from the supplied material. Reconstructing it would require guessing column types, status transitions, token locking, quota semantics, and RLS behavior, which could break production attempts/tokens. The client normalization is therefore a compatibility correction, **not proof that the backend scoring bug is fixed**.

## IRT status

IRT is **not active** in this package. Adding metadata columns does not constitute calibration. No parameter values are fabricated. No calibration routine or EAP/MLE estimator is enabled. The current result page will show a provisional score unless the server explicitly returns a calibrated IRT status and score.

Before claiming calibrated IRT, the system still needs:
1. An audited response dataset with participant/item response matrix and item-type definitions.
2. A sufficient sample size and representative calibration design.
3. A model selected separately for dichotomous PG and MCMA/category response behavior.
4. Parameter estimation, fit diagnostics, convergence checks, and calibration versioning.
5. A documented theta-to-0–100 transformation with reference population/scale constants.
6. Server-side scoring that consumes only approved calibrated item parameters.

PGK category scoring is not implemented because the supplied schema and examples do not define the per-statement category response structure. Do not treat it as MCMA exact-set scoring.

## Test and build

Run:
```bash
node --test tests/tka-scoring.test.cjs
```

For inline script syntax validation:
```bash
node - <<'NODE'
const fs=require('fs');
for (const file of ['app.html','admin.html']) {
  const html=fs.readFileSync(file,'utf8');
  const scripts=[...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)]
    .map(m=>m[1]).filter(s=>s.trim());
  for (const [i,src] of scripts.entries()) new Function(src);
  console.log(`${file}: ${scripts.length} inline scripts parsed`);
}
NODE
```

## Deployment sequence

1. Back up production database and source.
2. Run `SUPABASE-SCORING-AUDIT.sql` in staging and retain all result sets.
3. Inspect the actual RPC definitions and compare the question filters in start vs submit. Do not deploy a guessed replacement.
4. Apply the IRT metadata migration only if the audit confirms the `public.questions` table is the intended item bank. It does not turn IRT on.
5. Deploy `app.html` and `admin.html`.
6. Run the automated tests, then test real token attempts for PG A–E, numeric-index payloads, MCMA exact/partial/extra selections, empty responses, duplicate submission, token quota races, and admin/participant score parity.
7. Do not enable TKA PGK/category questions for production until the database RPC explicitly handles those types and the tests pass against Supabase.

## Known uncompleted work

- Server-side RPC scoring and its transaction/idempotency/security guarantees.
- Database-driven question-count parity between start and submit.
- PGK category data contract and scorer.
- Actual IRT calibration pipeline, model fit review, EAP/MLE estimation, and score transformation.
- End-to-end Supabase/browser verification.

These are intentionally reported as incomplete rather than marked done without access to the missing SQL/database evidence.


---

## Superseding implementation (14 December 2026)

The follow-up release adds `20261214_tka_scoring_autosave_fix.sql`, `20261214_tka_irt_calibration_schema.sql`, autosave/recovery wiring, and the updated admin answer breakdown. See `COGNERA-IRT-IMPLEMENTATION-REPORT.md` and `DEPLOYMENT-GUIDE-TKA-SCORING.md` for the current release status. The new SQL has not been executed against the live Supabase project in this workspace. IRT remains not calibrated.
