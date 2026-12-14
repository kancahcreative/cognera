# IRT Calibration Readiness — Do Not Activate Yet

The current audited dataset has 23 attempts (21 submitted), only 9 submitted attempts with non-empty answer objects, and 13 total answer entries. This is not a usable participant-by-item response matrix for empirical item calibration.

The release includes schema for versioned calibration runs, item parameters, and ability estimates. It intentionally does not create parameter values or report IRT scores.

Before calibration:

1. Correct scoring and autosave must be deployed and verified.
2. New valid participant responses must be collected across the intended item pool.
3. The item pool must be reviewed for item identity, exposure, content comparability, and answer-key correctness.
4. PG single-choice and PGK MCMA should be evaluated as dichotomous responses only if exact-set scoring is the approved operational rule and model fit supports it.
5. PGK category needs a separate documented response/score contract. It must not be silently treated as MCMA.
6. Select and justify the calibration model (2PL as a candidate for dichotomous items; 3PL only with adequate evidence; polytomous models only for genuinely polytomous scores).
7. Run calibration in a controlled psychometric runtime with convergence checks, standard errors, item-fit diagnostics, and reproducible versioning.
8. Approve a reference population and explicit theta-to-scale conversion before publishing transformed scores.

No universal sample-size threshold is hardcoded here. Required sample size depends on model, item pool, response distribution, parameter precision targets, and population design; a psychometrician must set and justify it.

Current public result status must remain `irt_status = not_calibrated`. A raw percentage is a provisional/classical score, not an IRT score.
