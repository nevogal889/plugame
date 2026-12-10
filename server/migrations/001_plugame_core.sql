-- Plugame core schema. Applied to the Supabase project on 2026-12-10.
-- Browsers use the publishable key and can only call the five functions below.

create table public.players (
  id uuid primary key,
  nick text not null check (nick ~ '^[A-Za-z0-9_.-]{2,16}$'),
  created_at timestamptz not null default now(),
  last_seen timestamptz not null default now()
);

create table public.rounds (
  id bigint generated always as identity primary key,
  player_id uuid not null references public.players(id) on delete cascade,
  game text not null check (game ~ '^[a-z0-9]{2,16}$'),
  seed text not null check (seed ~ '^[0-9]{1,12}$'),
  score integer not null check (score between 0 and 200000),
  timeline jsonb not null default '[]'::jsonb,
  daily date,
  created_at timestamptz not null default now()
);

create index rounds_game_recent on public.rounds (game, created_at desc);
create index rounds_player_recent on public.rounds (player_id, created_at desc);
create index rounds_daily_board on public.rounds (daily, game, score desc) where daily is not null;
create index rounds_recent on public.rounds (created_at desc);

alter table public.players enable row level security;
alter table public.rounds enable row level security;
revoke all on public.players from anon, authenticated;
revoke all on public.rounds from anon, authenticated;

create function public.register_player(p_id uuid, p_nick text)
returns text language plpgsql security definer set search_path = '' as $$
begin
  if p_id is null or p_nick is null or p_nick !~ '^[A-Za-z0-9_.-]{2,16}$' then
    raise exception 'invalid nickname';
  end if;
  insert into public.players (id, nick) values (p_id, p_nick)
  on conflict (id) do update set nick = excluded.nick, last_seen = now();
  return p_nick;
end $$;

create function public.submit_round(p_id uuid, p_game text, p_seed text, p_score integer, p_timeline jsonb, p_daily boolean default false)
returns bigint language plpgsql security definer set search_path = '' as $$
declare v_id bigint;
begin
  if not exists (select 1 from public.players where id = p_id) then
    raise exception 'unknown player';
  end if;
  if exists (select 1 from public.rounds where player_id = p_id and created_at > now() - interval '15 seconds') then
    raise exception 'too many rounds';
  end if;
  if p_timeline is null or jsonb_typeof(p_timeline) <> 'array' or jsonb_array_length(p_timeline) > 40 or octet_length(p_timeline::text) > 2000 then
    raise exception 'invalid timeline';
  end if;
  insert into public.rounds (player_id, game, seed, score, timeline, daily)
  values (p_id, p_game, p_seed, p_score, p_timeline, case when p_daily then (now() at time zone 'utc')::date end)
  returning id into v_id;
  update public.players set last_seen = now() where id = p_id;
  return v_id;
end $$;

create function public.get_rivals(p_game text, p_seed text default null, p_exclude uuid default null, p_n integer default 4)
returns table (nick text, score integer, timeline jsonb)
language sql stable security definer set search_path = '' as $$
  with pool as (
    select r.player_id, r.score, r.timeline, r.seed, r.created_at
    from public.rounds r
    where r.game = p_game and (p_exclude is null or r.player_id <> p_exclude)
    order by r.created_at desc
    limit 400
  ), one_each as (
    select distinct on (player_id) player_id, score, timeline, seed
    from pool
    order by player_id, (seed = p_seed) desc, random()
  )
  select p.nick, o.score, o.timeline
  from one_each o join public.players p on p.id = o.player_id
  order by (o.seed = p_seed) desc, random()
  limit least(greatest(coalesce(p_n, 4), 1), 8)
$$;

create function public.daily_board(p_game text, p_day date default null, p_limit integer default 20)
returns table (nick text, score integer)
language sql stable security definer set search_path = '' as $$
  select p.nick, max(r.score)::integer as score
  from public.rounds r join public.players p on p.id = r.player_id
  where r.game = p_game and r.daily = coalesce(p_day, (now() at time zone 'utc')::date)
  group by p.id, p.nick
  order by score desc
  limit least(greatest(coalesce(p_limit, 20), 1), 100)
$$;

create function public.live_counts()
returns table (game text, players integer)
language sql stable security definer set search_path = '' as $$
  select r.game, count(distinct r.player_id)::integer
  from public.rounds r
  where r.created_at > now() - interval '15 minutes'
  group by r.game
$$;

revoke execute on function public.register_player(uuid, text) from public, authenticated;
revoke execute on function public.submit_round(uuid, text, text, integer, jsonb, boolean) from public, authenticated;
revoke execute on function public.get_rivals(text, text, uuid, integer) from public, authenticated;
revoke execute on function public.daily_board(text, date, integer) from public, authenticated;
revoke execute on function public.live_counts() from public, authenticated;
grant execute on function public.register_player(uuid, text) to anon;
grant execute on function public.submit_round(uuid, text, text, integer, jsonb, boolean) to anon;
grant execute on function public.get_rivals(text, text, uuid, integer) to anon;
grant execute on function public.daily_board(text, date, integer) to anon;
grant execute on function public.live_counts() to anon;
