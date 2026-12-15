-- Drankin Weather core schema
-- Lifecycle: draft -> recruiting (Thu) -> locked (Fri night) -> live (Sat) -> complete

create extension if not exists "pgcrypto";

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  age integer not null default 18 check (age >= 13 and age <= 120),
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.challenges (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  status text not null check (status in ('draft', 'recruiting', 'locked', 'live', 'complete')),
  recruiting_ends_at timestamptz not null,
  live_at timestamptz not null,
  timezone text not null default 'America/Phoenix',
  invite_code text not null unique,
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now()
);

create table public.challenge_goals (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  name text not null,
  unit text not null,
  per_person_target numeric not null check (per_person_target > 0),
  locked_target numeric,
  requires_age_21 boolean not null default false,
  sort_order integer not null default 0,
  symbol_name text not null default 'circle',
  ring_hue double precision not null default 0.1
);

create table public.challenge_opt_ins (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  joined_at timestamptz not null default now(),
  unique (challenge_id, user_id)
);

create table public.contributions (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  goal_id uuid not null references public.challenge_goals (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  amount numeric not null check (amount > 0),
  created_at timestamptz not null default now()
);

create table public.goal_completions (
  goal_id uuid primary key references public.challenge_goals (id) on delete cascade,
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  completed_at timestamptz not null default now()
);

create table public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

create index contributions_challenge_goal_idx on public.contributions (challenge_id, goal_id);
create index opt_ins_challenge_idx on public.challenge_opt_ins (challenge_id);
create index chat_challenge_created_idx on public.chat_messages (challenge_id, created_at);

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, age, is_admin)
  values (
    new.id,
    nullif(new.raw_user_meta_data->>'display_name', ''),
    coalesce((new.raw_user_meta_data->>'age')::int, 18),
    coalesce((new.raw_app_meta_data->>'is_admin')::boolean, false)
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select coalesce(
    (select is_admin from public.profiles where id = auth.uid()),
    false
  );
$$;

create or replace function public.opt_in_count(p_challenge uuid)
returns integer
language sql
stable
as $$
  select count(*)::int from public.challenge_opt_ins where challenge_id = p_challenge;
$$;

create or replace function public.goal_current_total(p_goal uuid)
returns numeric
language sql
stable
as $$
  select coalesce(sum(amount), 0) from public.contributions where goal_id = p_goal;
$$;

create or replace view public.goal_progress
with (security_invoker = true)
as
select
  g.id as goal_id,
  g.challenge_id,
  g.name,
  g.unit,
  g.per_person_target,
  g.locked_target,
  g.requires_age_21,
  g.sort_order,
  g.symbol_name,
  g.ring_hue,
  public.goal_current_total(g.id) as current_total,
  coalesce(
    g.locked_target,
    g.per_person_target * public.opt_in_count(g.challenge_id)
  ) as target
from public.challenge_goals g;

create or replace function public.lock_challenge(p_challenge uuid)
returns public.challenges
language plpgsql
security definer
set search_path = public
as $$
declare
  c public.challenges;
  cnt integer;
begin
  if not public.is_admin() then
    raise exception 'admin only';
  end if;

  select * into c from public.challenges where id = p_challenge for update;
  if not found then
    raise exception 'challenge not found';
  end if;

  cnt := public.opt_in_count(p_challenge);

  update public.challenge_goals
  set locked_target = per_person_target * cnt
  where challenge_id = p_challenge;

  update public.challenges
  set status = 'locked'
  where id = p_challenge
  returning * into c;

  return c;
end;
$$;

create or replace function public.mark_challenge_live(p_challenge uuid)
returns public.challenges
language plpgsql
security definer
set search_path = public
as $$
declare
  c public.challenges;
begin
  if not public.is_admin() then
    raise exception 'admin only';
  end if;

  select * into c from public.challenges where id = p_challenge for update;
  if c.status = 'recruiting' then
    perform public.lock_challenge(p_challenge);
  end if;

  update public.challenges
  set status = 'live', live_at = now()
  where id = p_challenge
  returning * into c;

  return c;
end;
$$;

-- Contribution insert rules: opted in, live, age gate for alcohol
create or replace function public.enforce_contribution_rules()
returns trigger
language plpgsql
as $$
declare
  g public.challenge_goals;
  c public.challenges;
  p public.profiles;
begin
  select * into g from public.challenge_goals where id = new.goal_id;
  select * into c from public.challenges where id = new.challenge_id;
  select * into p from public.profiles where id = new.user_id;

  if c.status <> 'live' then
    raise exception 'logging only while live';
  end if;

  if not exists (
    select 1 from public.challenge_opt_ins
    where challenge_id = new.challenge_id and user_id = new.user_id
  ) then
    raise exception 'opt-in required';
  end if;

  if g.requires_age_21 and p.age < 21 then
    raise exception 'alcohol goals require age 21+';
  end if;

  return new;
end;
$$;

create trigger contributions_enforce_rules
  before insert on public.contributions
  for each row execute function public.enforce_contribution_rules();

create or replace function public.enforce_contribution_edit_window()
returns trigger
language plpgsql
as $$
begin
  if new.user_id <> old.user_id then
    raise exception 'cannot reassign contribution';
  end if;
  if now() > old.created_at + interval '30 minutes' then
    raise exception 'edit window closed';
  end if;
  if auth.uid() is distinct from old.user_id and not public.is_admin() then
    raise exception 'not owner';
  end if;
  return new;
end;
$$;

create trigger contributions_edit_window
  before update on public.contributions
  for each row execute function public.enforce_contribution_edit_window();

create or replace function public.maybe_complete_goal()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  t numeric;
  total numeric;
begin
  select coalesce(locked_target, per_person_target * public.opt_in_count(challenge_id))
    into t
  from public.challenge_goals
  where id = new.goal_id;

  total := public.goal_current_total(new.goal_id);

  if total >= t then
    insert into public.goal_completions (goal_id, challenge_id)
    values (new.goal_id, new.challenge_id)
    on conflict (goal_id) do nothing;
  end if;

  if not exists (
    select 1
    from public.challenge_goals g
    left join public.goal_completions gc on gc.goal_id = g.id
    where g.challenge_id = new.challenge_id
      and gc.goal_id is null
  ) then
    update public.challenges set status = 'complete' where id = new.challenge_id and status = 'live';
  end if;

  return new;
end;
$$;

create trigger contributions_maybe_complete
  after insert or update on public.contributions
  for each row execute function public.maybe_complete_goal();

-- RLS
alter table public.profiles enable row level security;
alter table public.challenges enable row level security;
alter table public.challenge_goals enable row level security;
alter table public.challenge_opt_ins enable row level security;
alter table public.contributions enable row level security;
alter table public.goal_completions enable row level security;
alter table public.chat_messages enable row level security;

create policy "profiles read authenticated"
  on public.profiles for select to authenticated
  using (true);

create policy "profiles update self"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "challenges read authenticated"
  on public.challenges for select to authenticated
  using (true);

create policy "challenges write admin"
  on public.challenges for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "goals read authenticated"
  on public.challenge_goals for select to authenticated
  using (true);

create policy "goals write admin"
  on public.challenge_goals for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "opt_ins read authenticated"
  on public.challenge_opt_ins for select to authenticated
  using (true);

create policy "opt_ins insert self while recruiting"
  on public.challenge_opt_ins for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.challenges c
      where c.id = challenge_id and c.status = 'recruiting'
    )
  );

create policy "contributions read authenticated"
  on public.contributions for select to authenticated
  using (true);

create policy "contributions insert self"
  on public.contributions for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "contributions update self"
  on public.contributions for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "goal_completions read authenticated"
  on public.goal_completions for select to authenticated
  using (true);

create policy "chat read authenticated"
  on public.chat_messages for select to authenticated
  using (true);

create policy "chat insert self"
  on public.chat_messages for insert to authenticated
  with check ((select auth.uid()) = user_id);

grant usage on schema public to anon, authenticated;
grant select, update on public.profiles to authenticated;
grant select on public.challenges, public.challenge_goals, public.challenge_opt_ins,
  public.contributions, public.goal_completions, public.chat_messages, public.goal_progress to authenticated;
grant insert on public.challenge_opt_ins, public.contributions, public.chat_messages to authenticated;
grant update on public.contributions to authenticated;
grant all on public.challenges, public.challenge_goals to authenticated;

-- Realtime
alter publication supabase_realtime add table public.contributions;
alter publication supabase_realtime add table public.challenge_goals;
alter publication supabase_realtime add table public.challenge_opt_ins;
alter publication supabase_realtime add table public.chat_messages;
alter publication supabase_realtime add table public.goal_completions;
alter publication supabase_realtime add table public.challenges;
