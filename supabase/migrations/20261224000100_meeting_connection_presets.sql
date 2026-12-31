-- 会議イベント作成画面で選択する「場所/オンライン接続情報」の登録テーブル。
-- 会議IDやパスコードを含むため、管理者のみ参照・編集できる。
create table if not exists public.meeting_connection_presets (
    id uuid primary key default gen_random_uuid(),
    label text not null unique check (btrim(label) <> ''),
    connection_info text not null check (btrim(connection_info) <> ''),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create or replace function public.cidm_touch_meeting_connection_presets_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at := now();
    return new;
end;
$$;

drop trigger if exists trg_meeting_connection_presets_updated_at on public.meeting_connection_presets;
create trigger trg_meeting_connection_presets_updated_at
before update on public.meeting_connection_presets
for each row
execute function public.cidm_touch_meeting_connection_presets_updated_at();

alter table public.meeting_connection_presets enable row level security;

revoke all on table public.meeting_connection_presets from public, anon;
grant select, insert, update, delete on table public.meeting_connection_presets to authenticated;

drop policy if exists "meeting_connection_presets_admin_all" on public.meeting_connection_presets;
create policy "meeting_connection_presets_admin_all"
on public.meeting_connection_presets
for all
to authenticated
using (public.cidm_is_admin())
with check (public.cidm_is_admin());
