-- 빌딩 낙하 주의 온라인 랭킹 (Supabase / PostgreSQL)
-- Supabase 프로젝트의 SQL Editor에 전체를 붙여넣고 한 번 실행한다. 다시 실행해도 안전하다.
-- 게임은 아래 세 함수만 부를 수 있고, 표에는 직접 접근하지 못한다.

create table if not exists public.bs_scores (
  player     uuid        not null,               -- 기기마다 만든 무작위 ID. 밖으로 내보내지 않는다
  mode       text        not null check (mode in ('all', 'day')),
  day        date        not null,               -- 전체 랭킹은 1970-01-01 고정
  name       text        not null,
  score      bigint      not null check (score > 0),
  stage      int         not null,
  floors     int         not null,
  weapon     smallint    not null,
  lv         smallint    not null,
  scored_at  timestamptz not null default now(), -- 최고 점수를 세운 때
  updated_at timestamptz not null default now(), -- 마지막으로 등록을 시도한 때
  primary key (player, mode, day)
);
create index if not exists bs_scores_rank on public.bs_scores (mode, day, score desc, scored_at);

alter table public.bs_scores enable row level security;
revoke all on public.bs_scores from public, anon, authenticated;

-- 점수 등록. 이전 최고 점수보다 높을 때만 점수가 바뀐다
create or replace function public.bs_submit(
  p_player uuid, p_name text, p_mode text, p_day date,
  p_score bigint, p_stage int, p_floors int, p_weapon int, p_lv int
) returns json
language plpgsql security definer set search_path = ''
as $$
declare
  v_today date := (now() at time zone 'Asia/Seoul')::date;
  v_day   date;
  v_name  text := btrim(p_name);
  v_max   numeric;
  v_last  timestamptz;
begin
  if p_player is null or p_mode is null or p_mode not in ('all', 'day') then
    raise exception 'score';
  end if;

  if v_name is null or v_name !~ '^[가-힣A-Za-z0-9_]{2,10}$'
     or v_name ~* '(운영자|관리자|admin|씨발|시발|병신|개새|fuck|nigg)' then
    raise exception 'name';
  end if;

  v_day := case
             when p_mode = 'all' then date '1970-01-01'
             else p_day
           end;
  -- 자정을 넘겨 끝난 판까지 받는다
  if v_day is null or (p_mode = 'day' and v_day not between v_today - 1 and v_today + 1) then
    raise exception 'day';
  end if;

  -- 게임에서 나올 수 없는 값은 거른다
  if p_score is null or p_score <= 0
     or p_stage is null or p_stage not between 1 and 500
     or p_floors is null or p_floors not between 0 and p_stage * 70
     or p_weapon is null or p_weapon not between 0 and 6
     or p_lv is null or p_lv not between 0 and 20 then
    raise exception 'score';
  end if;
  v_max := p_floors * 100.0 * (1 + p_stage * 0.1) * 4      -- 층 점수에 최대 콤보
         + 1650.0 * p_stage * (p_stage + 1) / 2            -- 철거 점수
         + 400.0 * p_floors + 30000;                       -- 타격과 방어 점수의 여유분
  if p_score > v_max then
    raise exception 'score';
  end if;

  select max(s.updated_at) into v_last from public.bs_scores s where s.player = p_player;
  if v_last > now() - interval '5 seconds' then
    raise exception 'rate';
  end if;

  insert into public.bs_scores as s (player, mode, day, name, score, stage, floors, weapon, lv)
  values (p_player, p_mode, v_day, v_name, p_score, p_stage, p_floors, p_weapon, p_lv)
  on conflict (player, mode, day) do update set
    name       = excluded.name,
    updated_at = now(),
    scored_at  = case when excluded.score > s.score then now()           else s.scored_at end,
    stage      = case when excluded.score > s.score then excluded.stage  else s.stage     end,
    floors     = case when excluded.score > s.score then excluded.floors else s.floors    end,
    weapon     = case when excluded.score > s.score then excluded.weapon else s.weapon    end,
    lv         = case when excluded.score > s.score then excluded.lv     else s.lv        end,
    score      = greatest(excluded.score, s.score);

  return json_build_object('ok', true);
end;
$$;

-- 상위 50명과 내 순위. 다른 사람의 player 값은 돌려주지 않는다
create or replace function public.bs_top(p_mode text, p_day date default null, p_player uuid default null)
returns json
language sql stable security definer set search_path = ''
as $$
  with ranked as (
    select s.player, s.name, s.score, s.stage, s.weapon, s.lv,
           row_number() over (order by s.score desc, s.scored_at) as rank
    from public.bs_scores s
    where s.mode = p_mode
      and s.day = case
                    when p_mode = 'all' then date '1970-01-01'
                    else p_day
                  end
  ), picked as (
    select r.rank, r.name, r.score, r.stage, r.weapon, r.lv, coalesce(r.player = p_player, false) as me
    from ranked r
    where r.rank <= 50 or r.player = p_player
  )
  select json_build_object(
    'rows', coalesce((select json_agg(p order by p.rank) from picked p where p.rank <= 50), '[]'::json),
    'me',   (select row_to_json(p) from picked p where p.me)
  );
$$;

-- 내 기록 모두 지우기
create or replace function public.bs_forget(p_player uuid) returns json
language plpgsql security definer set search_path = ''
as $$
begin
  delete from public.bs_scores s where s.player = p_player;
  return json_build_object('ok', true);
end;
$$;

revoke execute on function public.bs_submit(uuid, text, text, date, bigint, int, int, int, int) from public;
revoke execute on function public.bs_top(text, date, uuid) from public;
revoke execute on function public.bs_forget(uuid) from public;
grant execute on function public.bs_submit(uuid, text, text, date, bigint, int, int, int, int) to anon, authenticated;
grant execute on function public.bs_top(text, date, uuid) to anon, authenticated;
grant execute on function public.bs_forget(uuid) to anon, authenticated;
