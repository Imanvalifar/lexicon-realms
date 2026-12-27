create table if not exists public.notification_providers (
  channel text not null check (channel in ('email', 'sms')),
  name text not null,
  kind text not null check (kind in ('generic_http', 'arianet_sms', 'platform_otp')),
  enabled boolean not null default false,
  endpoint text not null default '',
  method text not null default 'POST',
  headers jsonb not null default '{}'::jsonb,
  body_template jsonb not null default '{}'::jsonb,
  secret_name text not null default '',
  template_id text not null default '',
  priority integer not null default 100,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (channel, name)
);

create table if not exists public.notification_events (
  event text primary key,
  channels text[] not null default array['email', 'sms'],
  enabled boolean not null default true
);

create table if not exists public.notification_deliveries (
  id bigserial primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  event text not null,
  channel text not null check (channel in ('email', 'sms')),
  provider text not null,
  status text not null check (status in ('sent', 'skipped', 'failed')),
  detail text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists notification_deliveries_user_created_idx
  on public.notification_deliveries (user_id, created_at desc);

create or replace function public.set_notification_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists notification_providers_set_updated_at on public.notification_providers;
create trigger notification_providers_set_updated_at
  before update on public.notification_providers
  for each row execute function public.set_notification_updated_at();

alter table public.notification_providers enable row level security;
alter table public.notification_events enable row level security;
alter table public.notification_deliveries enable row level security;

revoke all on public.notification_providers from anon, authenticated;
revoke all on public.notification_events from anon, authenticated;
revoke all on public.notification_deliveries from anon, authenticated;

insert into public.notification_providers
  (channel, name, kind, enabled, endpoint, method, headers, body_template, secret_name, priority)
values
  ('email', 'default', 'generic_http', false, '', 'POST', '{}'::jsonb,
   '{"to":"{{to}}","subject":"{{subject}}","text":"{{message}}"}'::jsonb,
   'EMAIL_PROVIDER_KEY', 100),
  ('sms', 'default', 'generic_http', false, '', 'POST', '{}'::jsonb,
   '{"to":"{{to}}","message":"{{message}}"}'::jsonb,
   'SMS_PROVIDER_KEY', 100)
on conflict (channel, name) do nothing;

insert into public.notification_providers (channel, name, kind, enabled, priority)
values
  ('email', 'platform', 'platform_otp', true, 200),
  ('sms', 'platform', 'platform_otp', true, 200)
on conflict (channel, name) do nothing;

insert into public.notification_events (event, channels, enabled)
values ('login', array['email', 'sms'], true)
on conflict (event) do nothing;
