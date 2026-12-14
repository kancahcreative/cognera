-- Read-only post-deployment verification for Cognera TKA scoring.

-- 1. Attempt scoring breakdown columns.
select column_name, data_type, is_nullable
from information_schema.columns
where table_schema='public'
  and table_name='tka_token_attempts'
  and column_name in ('correct_count','wrong_count','blank_count','answered_count','question_count','scoring_version')
order by column_name;

-- 2. Required RPC definitions and SECURITY DEFINER flags.
select p.oid::regprocedure as function_signature,
       p.prosecdef as security_definer,
       p.proconfig as function_settings
from pg_proc p
join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'
  and p.proname in ('save_tka_token_answers','get_tka_token_attempt_state','submit_tka_token_attempt')
order by p.proname, p.oid::regprocedure::text;

-- 3. Ensure attempts' saved answer counts and scoring arithmetic are inspectable.
select id, tryout_id, status, score, correct_count, wrong_count,
       blank_count, answered_count, question_count, scoring_version,
       case when status='submitted' and correct_count is not null
                  and wrong_count is not null and blank_count is not null
                  and question_count is not null
            then correct_count + wrong_count + blank_count = question_count
            else null end as count_arithmetic_valid
from public.tka_token_attempts
order by started_at desc
limit 100;

-- 4. Question membership counts by tryout; compare with validate/start responses.
select tryout_id, count(*) as active_tryout_questions
from public.questions
where coalesce(active,true)=true and kind='tryout'
group by tryout_id
order by tryout_id;

-- 5. IRT must remain uncalibrated until empirical calibration has been reviewed.
select calibration_status, count(*) as item_count,
       count(*) filter (where irt_a is not null and irt_b is not null) as items_with_ab
from public.questions
group by calibration_status
order by calibration_status;
