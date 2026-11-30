-- Speed up access rules and remove duplicate indexes.
-- Applied to the live database on 30 Nov 2026 (Supabase SQL editor).
--
-- 1) About 160 access rules call auth.uid() (who is signed in?) directly.
--    Postgres then re-checks it for EVERY row it reads, which gets slower as
--    tables grow. Wrapping it as (select auth.uid()) makes Postgres work it out
--    once per query. Same answer, less work. Nobody's access changes: each
--    rule is rewritten with the exact same logic.
-- 2) Five indexes were exact duplicates of another index on the same table.
--    Each duplicate slows every save on that table and wastes space. One copy
--    of each stays.

begin;

do $$
declare
  r record;
  nq text;
  nw text;
  n int := 0;
begin
  for r in
    select tablename, policyname, qual, with_check
      from pg_policies
     where schemaname = 'public'
       and (coalesce(qual,'') ~ 'auth\.(uid|role|jwt)\(\)' or coalesce(with_check,'') ~ 'auth\.(uid|role|jwt)\(\)')
  loop
    nq := r.qual; nw := r.with_check;
    -- protect calls that are already wrapped, wrap the bare ones, then restore
    nq := replace(replace(replace(nq, '( SELECT auth.uid() AS uid)', '@@U@@'), '( SELECT auth.role() AS role)', '@@R@@'), '( SELECT auth.jwt() AS jwt)', '@@J@@');
    nw := replace(replace(replace(nw, '( SELECT auth.uid() AS uid)', '@@U@@'), '( SELECT auth.role() AS role)', '@@R@@'), '( SELECT auth.jwt() AS jwt)', '@@J@@');
    nq := replace(replace(replace(nq, 'auth.uid()', '@@U@@'), 'auth.role()', '@@R@@'), 'auth.jwt()', '@@J@@');
    nw := replace(replace(replace(nw, 'auth.uid()', '@@U@@'), 'auth.role()', '@@R@@'), 'auth.jwt()', '@@J@@');
    nq := replace(replace(replace(nq, '@@U@@', '(select auth.uid())'), '@@R@@', '(select auth.role())'), '@@J@@', '(select auth.jwt())');
    nw := replace(replace(replace(nw, '@@U@@', '(select auth.uid())'), '@@R@@', '(select auth.role())'), '@@J@@', '(select auth.jwt())');
    if nq is distinct from r.qual or nw is distinct from r.with_check then
      execute format('alter policy %I on public.%I%s%s', r.policyname, r.tablename,
                     case when nq is not null then ' using (' || nq || ')' else '' end,
                     case when nw is not null then ' with check (' || nw || ')' else '' end);
      n := n + 1;
    end if;
  end loop;
  raise notice 'rewrote % access rules', n;
end $$;

-- duplicates (the other identical index on each table stays)
drop index if exists public.idx_dept_job_activity_comment_job;   -- same as dept_job_activity_comment_idx
drop index if exists public.dept_job_activity_mentions_idx;      -- same as dept_job_activity_mentions_gin
drop index if exists public.idx_lead_activity_comment_lead;      -- same as lead_activity_comment_idx
drop index if exists public.lead_activity_mentions_idx;          -- same as lead_activity_mentions_gin
drop index if exists public.soa_mentions_idx;                    -- same as sales_order_activity_mentions_gin

commit;
