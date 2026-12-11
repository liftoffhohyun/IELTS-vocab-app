-- 관리자 비밀번호를 한 줄로 바꿀 수 있게 정리합니다.
-- Supabase → SQL Editor 에 붙여 넣고 Run.

create table if not exists public.app_settings (
  k text primary key,
  v text not null
);

alter table public.app_settings enable row level security;

insert into public.app_settings (k, v)
values ('admin_pass', 'ielts600-hohyun-2026')
on conflict (k) do nothing;

create or replace function public.get_scores(pass text)
returns table (
  nickname text, day int, mode text, score int, total int, created_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
declare expected text;
begin
  select s.v into expected from public.app_settings s where s.k = 'admin_pass';
  if expected is null or pass is distinct from expected then
    raise exception 'not allowed';
  end if;
  return query
    select sc.nickname, sc.day, sc.mode, sc.score, sc.total, sc.created_at
    from public.scores sc
    order by sc.created_at desc
    limit 1000;
end;
$$;

grant execute on function public.get_scores(text) to anon;

-- 이제 비밀번호를 바꾸려면 이 한 줄만 실행하면 됩니다:
-- update public.app_settings set v = '새비밀번호' where k = 'admin_pass';
