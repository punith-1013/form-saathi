-- Staff can request an account from FormSaathi. New profiles remain inactive
-- until an institution administrator verifies and approves them.

alter table public.staff_memberships
  add column if not exists full_name text not null default '';

create or replace function private.create_pending_staff_membership()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_institution text;
  v_location text;
begin
  -- Customer guest accounts must not become staff profiles.
  if coalesce(new.is_anonymous, false) then
    return new;
  end if;

  if coalesce(new.raw_user_meta_data ->> 'formsaathi_staff_signup', '') <> 'true' then
    return new;
  end if;

  v_name := nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'full_name'), '');
  v_institution := nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'institution_name'), '');
  v_location := nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'default_location'), '');

  if v_name is null or pg_catalog.length(v_name) > 120
      or v_institution is null or pg_catalog.length(v_institution) > 160
      or v_location is null or pg_catalog.length(v_location) > 160 then
    raise exception 'Enter a valid staff name, institution, and branch or office.';
  end if;

  insert into public.staff_memberships
    (user_id, full_name, institution_name, default_location, role, active)
  values
    (new.id, v_name, v_institution, v_location, 'staff', false)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists formsaathi_staff_signup on auth.users;
create trigger formsaathi_staff_signup
  after insert on auth.users
  for each row execute function private.create_pending_staff_membership();

revoke all on function private.create_pending_staff_membership() from public, anon, authenticated;
