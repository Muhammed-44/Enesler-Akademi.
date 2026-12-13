create table if not exists public.qr_logins ( id uuid primary key default gen_random_uuid(), secret_hash text not null, device text, status text not null default 'pending' check (status in ('pending','approved')), user_id uuid references auth.users(id) on delete cascade, token_hash text, approver text, created_at timestamptz not null default now(), expires_at timestamptz not null default (now() + interval '2 minutes') );
create index if not exists qr_logins_exp on public.qr_logins (expires_at);
alter table public.qr_logins enable row level security;
revoke all on public.qr_logins from anon, authenticated;
select true as v9_kurulum_tamam;
