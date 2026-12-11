-- IELTS 단어 앱 · 익명 점수 기록
-- Supabase 대시보드 → SQL Editor 에 붙여 넣고 실행하세요.
-- 저장되는 것: 닉네임(자유 입력, 비워도 됨), 날짜(day), 문제 유형, 점수, 시각. 이름·이메일·기기 정보는 받지 않습니다.

create table if not exists public.scores (
  id bigint generated always as identity primary key,
  nickname text check (char_length(nickname) <= 20),
  day int check (day between 1 and 30),
  mode text check (mode in ('w2m', 'cloze')),
  score int check (score between 0 and 20),
  total int check (total between 1 and 20),
  created_at timestamptz not null default now()
);

alter table public.scores enable row level security;

-- 공개 페이지는 '넣기'만 할 수 있습니다.
drop policy if exists "public can insert scores" on public.scores;
create policy "public can insert scores"
  on public.scores for insert to anon with check (true);

-- 읽기는 아래 함수(비밀번호 필요)로만 허용합니다. 테이블 직접 조회는 막혀 있습니다.
create or replace function public.get_scores(pass text)
returns table (
  nickname text, day int, mode text, score int, total int, created_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
begin
  if pass is distinct from 'ielts600-hohyun-2026' then
    raise exception 'not allowed';
  end if;
  return query
    select s.nickname, s.day, s.mode, s.score, s.total, s.created_at
    from public.scores s
    order by s.created_at desc
    limit 1000;
end;
$$;

grant execute on function public.get_scores(text) to anon;
