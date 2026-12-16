-- 할 일 앱용 테이블 : 한 사람당 한 줄에 할 일 전체를 저장해요
create table if not exists public.todo_data (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

-- 보안 : 로그인한 본인 것만 읽고 쓸 수 있게
alter table public.todo_data enable row level security;

-- 다시 실행해도 에러가 나지 않도록 기존 규칙을 먼저 지워요
drop policy if exists "본인 데이터 읽기" on public.todo_data;
drop policy if exists "본인 데이터 추가" on public.todo_data;
drop policy if exists "본인 데이터 수정" on public.todo_data;

create policy "본인 데이터 읽기" on public.todo_data
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "본인 데이터 추가" on public.todo_data
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "본인 데이터 수정" on public.todo_data
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

grant select, insert, update on public.todo_data to authenticated;
