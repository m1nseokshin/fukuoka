-- 후쿠오카 3박 4일 실시간 공동 편집용 테이블 (로그인 없이 비공개 룸 키로 동기화)
-- Supabase 대시보드 > SQL Editor에 그대로 붙여 넣고 Run을 누르세요.

create table if not exists public.trip_plans (
  id text primary key,
  schedule jsonb not null,
  budget jsonb not null default '{"fx":"930","rows":[]}'::jsonb,
  checklist jsonb not null default '{}'::jsonb,
  updated_by text,
  updated_at timestamptz not null default now()
);

-- RLS 활성화 및 우리 여행 룸(fukuoka-2027-main) 읽기/쓰기 허용
alter table public.trip_plans enable row level security;

drop policy if exists "allow_private_fukuoka_room" on public.trip_plans;
create policy "allow_private_fukuoka_room"
  on public.trip_plans
  for all
  to anon, authenticated
  using (id = 'fukuoka-2027-main')
  with check (id = 'fukuoka-2027-main');

-- 실시간(Realtime) 동기화 켜기
alter publication supabase_realtime add table public.trip_plans;
