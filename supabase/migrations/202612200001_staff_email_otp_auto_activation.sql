-- Self-registered staff become active after Supabase confirms their email.
-- This removes manual application approval; use only for a controlled demo.
create or replace function public.activate_formsaathi_staff_after_email_confirmation()
returns trigger
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_full_name text;
  v_institution text;
  v_location text;
  v_email text;
begin
  if tg_op = 'UPDATE' and old.email_confirmed_at is not null then
    return new;
  end if;
  if new.email_confirmed_at is null
     or coalesce(new.raw_user_meta_data->>'formsaathi_staff_signup', 'false') <> 'true' then
    return new;
  end if;

  v_full_name := left(trim(coalesce(new.raw_user_meta_data->>'full_name', '')), 120);
  v_institution := left(trim(coalesce(new.raw_user_meta_data->>'institution_name', '')), 180);
  v_location := left(trim(coalesce(new.raw_user_meta_data->>'default_location', '')), 180);
  v_email := lower(trim(coalesce(new.email, '')));

  if v_full_name = '' or v_institution = '' or v_location = '' or v_email = '' then
    return new;
  end if;

  insert into public.staff_applications
    (user_id, full_name, institution_name, default_location, work_email, status)
  values
    (new.id, v_full_name, v_institution, v_location, v_email, 'approved')
  on conflict (user_id) do update set
    full_name = excluded.full_name,
    institution_name = excluded.institution_name,
    default_location = excluded.default_location,
    work_email = excluded.work_email,
    status = 'approved';

  insert into public.staff_memberships
    (user_id, full_name, institution_name, default_location, role, active)
  values
    (new.id, v_full_name, v_institution, v_location, 'staff', true)
  on conflict (user_id) do update set
    full_name = excluded.full_name,
    institution_name = excluded.institution_name,
    default_location = excluded.default_location,
    active = true;

  return new;
end;
$$;

revoke all on function public.activate_formsaathi_staff_after_email_confirmation()
  from public, anon, authenticated;

drop trigger if exists formsaathi_staff_auto_activation on auth.users;
create trigger formsaathi_staff_auto_activation
after insert or update on auth.users
for each row execute function public.activate_formsaathi_staff_after_email_confirmation();
