-- OTP-verified staff applications. The follow-up auto-activation migration
-- creates an active staff_memberships row after email confirmation.
alter table public.staff_memberships
  add column if not exists full_name text not null default '';

create table if not exists public.staff_applications (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  institution_name text not null,
  default_location text not null,
  work_email text not null,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);
alter table public.staff_applications enable row level security;
revoke all on public.staff_applications from anon, authenticated, public;

create or replace function public.record_formsaathi_staff_application()
returns trigger
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
begin
  if coalesce(new.raw_user_meta_data->>'formsaathi_staff_signup', 'false') = 'true' then
    insert into public.staff_applications
      (user_id, full_name, institution_name, default_location, work_email)
    values (
      new.id,
      left(trim(coalesce(new.raw_user_meta_data->>'full_name', '')), 120),
      left(trim(coalesce(new.raw_user_meta_data->>'institution_name', '')), 180),
      left(trim(coalesce(new.raw_user_meta_data->>'default_location', '')), 180),
      lower(trim(coalesce(new.email, '')))
    ) on conflict (user_id) do nothing;
  end if;
  return new;
end;
$$;
revoke all on function public.record_formsaathi_staff_application() from public, anon, authenticated;
drop trigger if exists formsaathi_staff_application_on_signup on auth.users;
create trigger formsaathi_staff_application_on_signup
after insert on auth.users
for each row execute function public.record_formsaathi_staff_application();

-- OTP delivery uses Supabase Auth's email template. It must contain {{ .Token }}.
