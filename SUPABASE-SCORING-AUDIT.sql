-- READ-ONLY TKA scoring and IRT audit. Safe to run in Supabase SQL Editor.
-- This script intentionally does not alter schema, rows, functions, grants, or RLS.

-- 1. Relevant table columns.
select table_name, column_name, data_type, udt_name, is_nullable, column_default
from information_schema.columns
where table_schema='public'
  and table_name in ('questions','tryouts','tka_token_attempts','tka_access_tokens')
order by table_name, ordinal_position;

-- 2. Exact installed RPC signatures and definitions (required before replacing RPCs).
select p.oid::regprocedure as function_signature,
       pg_get_functiondef(p.oid) as function_definition,
       p.prosecdef as security_definer,
       p.proconfig as function_settings
from pg_proc p
join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'
  and p.proname in ('submit_tka_token_attempt','start_tka_token_attempt',
                    'validate_tka_token','admin_create_tka_token')
order by p.proname, p.oid::regprocedure::text;

-- 3. RLS state and policies.
select c.relname as table_name, c.relrowsecurity as rls_enabled,
       c.relforcerowsecurity as force_rls
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname in ('questions','tryouts','tka_token_attempts','tka_access_tokens')
order by c.relname;

select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname='public'
  and tablename in ('questions','tryouts','tka_token_attempts','tka_access_tokens')
order by tablename, policyname;

-- 4. Triggers and indexes.
select c.relname as table_name, t.tgname as trigger_name,
       pg_get_triggerdef(t.oid) as trigger_definition
from pg_trigger t
join pg_class c on c.oid=t.tgrelid
join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname in ('questions','tka_token_attempts','tka_access_tokens')
  and not t.tgisinternal
order by c.relname, t.tgname;

select tablename, indexname, indexdef
from pg_indexes
where schemaname='public'
  and tablename in ('questions','tka_token_attempts','tka_access_tokens')
order by tablename, indexname;

-- 5. Question type/key inventory. Review actual options JSON before defining category scoring.
select coalesce(options->>'type','single_choice') as question_type,
       coalesce(kind,'(NULL)') as kind,
       count(*) as question_count,
       count(*) filter (where answer is not null and btrim(answer::text)<>'') as has_answer_field,
       count(*) filter (where correct_answer is not null and btrim(correct_answer)<>'') as has_correct_answer
from public.questions
group by 1,2
order by 2,1;

-- 6. Example requested in the audit prompt; IDs missing from this project return no rows.
select id, answer, correct_answer, kind, options, tryout_id, active
from public.questions
where id in (603,604,605,607,608,609,610,611,612)
order by id;
