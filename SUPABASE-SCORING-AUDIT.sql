-- READ-ONLY AUDIT: run in Supabase SQL Editor; does not modify data/schema.
-- Returns question columns, TKA attempt columns, and installed RPC definitions.

select table_name, column_name, data_type, udt_name, is_nullable
from information_schema.columns
where table_schema = 'public'
  and table_name in ('questions', 'tka_token_attempts', 'tryout_attempts')
order by table_name, ordinal_position;

select p.oid::regprocedure as function_signature,
       pg_get_functiondef(p.oid) as function_definition
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in (
    'submit_tka_token_attempt',
    'start_tka_token_attempt',
    'validate_tka_token'
  )
order by p.proname, p.oid::regprocedure::text;

select c.relname as table_name,
       t.tgname as trigger_name,
       pg_get_triggerdef(t.oid) as trigger_definition
from pg_trigger t
join pg_class c on c.oid = t.tgrelid
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in ('questions', 'tka_token_attempts')
  and not t.tgisinternal
order by c.relname, t.tgname;
