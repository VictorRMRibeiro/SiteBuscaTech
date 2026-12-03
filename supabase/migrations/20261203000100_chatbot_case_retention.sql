create extension if not exists pg_cron with schema pg_catalog;

grant usage on schema cron to postgres;
grant all privileges on all tables in schema cron to postgres;

alter table public.chatbot_cases
  add column if not exists closed_at timestamptz;

alter table public.chatbot_cases
  alter column privacy_notice_version set default '2026-12-03-retention-90d';

-- Give existing completed/cancelled cases a fresh 90-day period from rollout.
update public.chatbot_cases
set closed_at = now()
where service_status in ('returned', 'cancelled')
  and closed_at is null;

create index if not exists chatbot_cases_closed_at_retention_idx
  on public.chatbot_cases (closed_at)
  where service_status in ('returned', 'cancelled') and closed_at is not null;

create or replace function private.purge_expired_chatbot_cases()
returns bigint
language plpgsql
security definer
set search_path = pg_catalog
as $$
declare
  v_deleted bigint;
begin
  delete from public.chatbot_cases
  where service_status in ('returned', 'cancelled')
    and closed_at is not null
    and closed_at <= now() - interval '90 days';

  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

revoke all on function private.purge_expired_chatbot_cases() from public, anon, authenticated, service_role;
grant execute on function private.purge_expired_chatbot_cases() to postgres;

select cron.schedule(
  'buscatech-purge-closed-cases-90d',
  '0 6 * * *',
  'select private.purge_expired_chatbot_cases();'
);