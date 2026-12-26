-- 후쿠오카 3박 4일 실시간 공동 편집용 테이블 (로그인 없이 비공개 룸 키로 동기화)
-- Supabase 프로젝트(fukuoka-trip)에 이미 적용된 스키마입니다.

create table if not exists public.trip_plans (
  id text primary key,
  schedule jsonb not null,
  budget jsonb not null default '{"fx":"930","rows":[]}'::jsonb,
  checklist jsonb not null default '{}'::jsonb,
  updated_by text,
  updated_at timestamptz not null default now()
);

-- RLS 활성화 및 우리 여행 룸(fukuoka-2027-main) 읽기·쓰기·수정만 허용 (삭제 차단)
alter table public.trip_plans enable row level security;

grant select, insert, update on table public.trip_plans to anon, authenticated;

create policy "trip_plans_select_room"
  on public.trip_plans
  for select
  to anon, authenticated
  using (id = 'fukuoka-2027-main');

create policy "trip_plans_insert_room"
  on public.trip_plans
  for insert
  to anon, authenticated
  with check (id = 'fukuoka-2027-main');

create policy "trip_plans_update_room"
  on public.trip_plans
  for update
  to anon, authenticated
  using (id = 'fukuoka-2027-main')
  with check (id = 'fukuoka-2027-main');

-- 실시간(Realtime) 동기화 켜기
alter publication supabase_realtime add table public.trip_plans;
