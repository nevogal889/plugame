-- Plugame: link between a Claude Code session and the Plugame page.
-- The plugin sends only a random pairing code, a short session tag and one state word.
-- No prompts, file names, paths or other session content are stored.

create table if not exists public.agent_links (
  code text not null,
  sid text not null default '',
  state text not null,
  updated_at timestamptz not null default now(),
  primary key (code, sid)
);
create index if not exists agent_links_updated_idx on public.agent_links (updated_at);
alter table public.agent_links enable row level security;

create or replace function public.agent_set(p_code text, p_sid text, p_state text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare n int;
begin
  if p_code is null or p_code !~ '^[a-f0-9]{32}$' then return false; end if;
  if p_state is null or p_state not in ('idle','working','needs_you','done','ended') then return false; end if;
  p_sid := coalesce(p_sid, '');
  if p_sid !~ '^[A-Za-z0-9_-]{0,12}$' then return false; end if;

  delete from agent_links where updated_at < now() - interval '24 hours';

  if p_state = 'ended' then
    delete from agent_links where code = p_code and sid = p_sid;
    return true;
  end if;

  select count(*) into n from agent_links where code = p_code;
  if n >= 20 and not exists (select 1 from agent_links where code = p_code and sid = p_sid) then
    delete from agent_links where code = p_code and sid = (
      select sid from agent_links where code = p_code order by updated_at asc limit 1);
  end if;

  insert into agent_links (code, sid, state, updated_at)
  values (p_code, p_sid, p_state, now())
  on conflict (code, sid) do update set state = excluded.state, updated_at = now();
  return true;
end;
$$;

create or replace function public.agent_get(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare r record;
begin
  if p_code is null or p_code !~ '^[a-f0-9]{32}$' then
    return jsonb_build_object('state', 'none', 'sessions', 0);
  end if;
  select
    count(*) as sessions,
    count(*) filter (where state = 'needs_you') as needs,
    count(*) filter (where state = 'working' and updated_at > now() - interval '2 hours') as working,
    count(*) filter (where state = 'done') as done,
    max(updated_at) as last
  into r
  from agent_links
  where code = p_code and updated_at > now() - interval '12 hours';

  return jsonb_build_object(
    'state', case
      when r.sessions = 0 then 'none'
      when r.needs > 0 then 'needs_you'
      when r.working > 0 then 'working'
      when r.done > 0 then 'done'
      else 'idle' end,
    'sessions', r.sessions,
    'age', case when r.last is null then null else floor(extract(epoch from (now() - r.last)))::int end
  );
end;
$$;

revoke all on function public.agent_set(text, text, text) from public, authenticated;
revoke all on function public.agent_get(text) from public, authenticated;
grant execute on function public.agent_set(text, text, text) to anon;
grant execute on function public.agent_get(text) to anon;
