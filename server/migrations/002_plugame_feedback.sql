-- In-product feedback questions. Applied to the Supabase project on 2026-12-10.
-- Add, edit or switch off questions in the `questions` table; the site reads the active ones.

create table public.questions (
  id text primary key check (id ~ '^[a-z0-9_]{2,32}$'),
  ord integer not null default 0,
  kind text not null check (kind in ('choice','text')),
  prompt text not null check (length(prompt) between 3 and 200),
  options jsonb not null default '[]'::jsonb,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.answers (
  id bigint generated always as identity primary key,
  question_id text not null references public.questions(id) on delete cascade,
  player_id uuid not null,
  choice text,
  body text check (body is null or length(body) <= 500),
  created_at timestamptz not null default now(),
  unique (question_id, player_id)
);
create index answers_player_recent on public.answers (player_id, created_at desc);

alter table public.questions enable row level security;
alter table public.answers enable row level security;
revoke all on public.questions from anon, authenticated;
revoke all on public.answers from anon, authenticated;

create function public.get_questions()
returns table (id text, kind text, prompt text, options jsonb)
language sql stable security definer set search_path = '' as $$
  select q.id, q.kind, q.prompt, q.options from public.questions q where q.active order by q.ord, q.id
$$;

create function public.submit_answer(p_player uuid, p_question text, p_choice text default null, p_body text default null)
returns boolean language plpgsql security definer set search_path = '' as $$
declare q public.questions%rowtype; v_body text := nullif(btrim(coalesce(p_body, '')), '');
begin
  if p_player is null then raise exception 'missing player'; end if;
  select * into q from public.questions where id = p_question and active;
  if not found then raise exception 'unknown question'; end if;
  if q.kind = 'choice' then
    if p_choice is null or not (q.options ? p_choice) then raise exception 'invalid choice'; end if;
    v_body := null;
  else
    if v_body is null or length(v_body) > 500 then raise exception 'invalid text'; end if;
    p_choice := null;
  end if;
  if (select count(*) from public.answers where player_id = p_player and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'too many answers';
  end if;
  insert into public.answers (question_id, player_id, choice, body) values (q.id, p_player, p_choice, v_body)
  on conflict (question_id, player_id) do update set choice = excluded.choice, body = excluded.body, created_at = now();
  return true;
end $$;

revoke execute on function public.get_questions() from public, authenticated;
revoke execute on function public.submit_answer(uuid, text, text, text) from public, authenticated;
grant execute on function public.get_questions() to anon;
grant execute on function public.submit_answer(uuid, text, text, text) to anon;

insert into public.questions (id, ord, kind, prompt, options) values
 ('games_wanted', 1, 'text', 'Which games would you like to see here?', '[]'),
 ('three_minute', 2, 'choice', 'Would rounds of about 3 minutes work for you?', '["Yes, I would play them","Sometimes","No, keep it to 90 seconds"]'),
 ('when_play', 3, 'choice', 'When do you play Plugame?', '["While my AI agent works","On a break","Both"]'),
 ('anything_else', 4, 'text', 'Anything else we should change or add?', '[]');
