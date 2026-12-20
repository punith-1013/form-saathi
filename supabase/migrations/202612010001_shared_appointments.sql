-- Shared multi-device appointments for participating FormSaathi institutions.
-- Run this migration in the Supabase SQL Editor before configuring the app.

create extension if not exists pgcrypto;
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists public.staff_memberships (
  user_id uuid primary key references auth.users(id) on delete cascade,
  institution_name text not null,
  default_location text not null default '',
  role text not null default 'staff' check (role in ('staff', 'manager')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.appointment_slots (
  id uuid primary key default gen_random_uuid(),
  institution_name text not null,
  service_type text not null check (service_type in ('Bank', 'Government service center')),
  service text not null,
  location text not null,
  visit_date date not null,
  time_slot text not null,
  counter text not null,
  capacity integer not null check (capacity between 1 and 200),
  status text not null default 'published' check (status in ('published', 'cancelled')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  unique (institution_name, location, service_type, service, visit_date, time_slot, counter)
);

create table if not exists public.appointment_requests (
  id uuid primary key default gen_random_uuid(),
  slot_id uuid not null references public.appointment_slots(id),
  customer_id uuid not null references auth.users(id),
  institution_name text not null,
  service_type text not null,
  service text not null,
  location text not null,
  visit_date date not null,
  time_slot text not null,
  counter text not null,
  customer_name text not null check (length(trim(customer_name)) between 1 and 120),
  customer_note text not null default '' check (length(customer_note) <= 500),
  status text not null default 'Pending' check (status in ('Pending', 'Booked', 'Declined', 'Cancelled', 'Arrived', 'Called to counter', 'Completed')),
  token_no integer,
  decline_reason text not null default '',
  created_at timestamptz not null default now(),
  unique (institution_name, location, visit_date, token_no)
);

create table if not exists private.appointment_token_sequences (
  institution_name text not null,
  location text not null,
  visit_date date not null,
  last_issued_token integer not null default 0,
  primary key (institution_name, location, visit_date)
);
revoke all on table private.appointment_token_sequences from public, anon, authenticated;

create index if not exists appointment_slots_public_date_idx
  on public.appointment_slots (visit_date, institution_name, service_type, service)
  where status = 'published';
create index if not exists appointment_requests_customer_idx
  on public.appointment_requests (customer_id, created_at desc);
create index if not exists appointment_requests_staff_idx
  on public.appointment_requests (institution_name, status, visit_date);

create or replace function public.is_active_staff(p_institution_name text)
returns boolean
language sql stable security definer
set search_path = public, auth, pg_temp
as $$
  select exists (
    select 1 from public.staff_memberships m
    where m.user_id = auth.uid()
      and m.active
      and lower(trim(m.institution_name)) = lower(trim(p_institution_name))
  );
$$;

alter table public.staff_memberships enable row level security;
alter table public.appointment_slots enable row level security;
alter table public.appointment_requests enable row level security;

drop policy if exists staff_read_own_membership on public.staff_memberships;
create policy staff_read_own_membership on public.staff_memberships
  for select to authenticated using (user_id = auth.uid() and active);

drop policy if exists public_read_published_slots on public.appointment_slots;
create policy public_read_published_slots on public.appointment_slots
  for select to anon, authenticated
  using (status = 'published' or public.is_active_staff(institution_name));

drop policy if exists staff_insert_slots on public.appointment_slots;
create policy staff_insert_slots on public.appointment_slots
  for insert to authenticated
  with check (created_by = auth.uid() and public.is_active_staff(institution_name));

drop policy if exists staff_update_slots on public.appointment_slots;
create policy staff_update_slots on public.appointment_slots
  for update to authenticated
  using (public.is_active_staff(institution_name))
  with check (public.is_active_staff(institution_name));

drop policy if exists customer_or_staff_read_requests on public.appointment_requests;
create policy customer_or_staff_read_requests on public.appointment_requests
  for select to authenticated
  using (customer_id = auth.uid() or public.is_active_staff(institution_name));

grant select on public.appointment_slots to anon, authenticated;
grant insert, update on public.appointment_slots to authenticated;
grant select on public.staff_memberships to authenticated;
grant select on public.appointment_requests to authenticated;

create or replace function public.open_slot_counts()
returns table (slot_id uuid, remaining integer)
language sql stable security definer
set search_path = public, pg_temp
as $$
  select s.id,
    greatest(0, s.capacity - count(r.id)::integer) as remaining
  from public.appointment_slots s
  left join public.appointment_requests r
    on r.slot_id = s.id and r.status not in ('Cancelled', 'Declined')
  where s.status = 'published' and s.visit_date >= current_date
  group by s.id, s.capacity;
$$;
grant execute on function public.open_slot_counts() to anon, authenticated;

create or replace function public.request_appointment(
  p_slot_id uuid,
  p_customer_name text,
  p_customer_note text default ''
)
returns public.appointment_requests
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_slot public.appointment_slots%rowtype;
  v_count integer;
  v_request public.appointment_requests%rowtype;
begin
  if auth.uid() is null then raise exception 'Sign in to request an appointment.'; end if;
  if length(trim(coalesce(p_customer_name, ''))) not between 1 and 120 then
    raise exception 'Enter a valid customer name.';
  end if;
  if length(coalesce(p_customer_note, '')) > 500 then raise exception 'Note is too long.'; end if;

  select * into v_slot from public.appointment_slots where id = p_slot_id for update;
  if not found or v_slot.status <> 'published' or v_slot.visit_date < current_date then
    raise exception 'This appointment slot is no longer available.';
  end if;
  select count(*)::integer into v_count from public.appointment_requests r
    where r.slot_id = p_slot_id and r.status not in ('Cancelled', 'Declined');
  if v_count >= v_slot.capacity then raise exception 'This appointment slot is full.'; end if;

  insert into public.appointment_requests (
    slot_id, customer_id, institution_name, service_type, service, location,
    visit_date, time_slot, counter, customer_name, customer_note
  ) values (
    v_slot.id, auth.uid(), v_slot.institution_name, v_slot.service_type,
    v_slot.service, v_slot.location, v_slot.visit_date, v_slot.time_slot,
    v_slot.counter, trim(p_customer_name), trim(coalesce(p_customer_note, ''))
  ) returning * into v_request;
  return v_request;
end;
$$;
grant execute on function public.request_appointment(uuid, text, text) to authenticated;

create or replace function public.staff_accept_appointment(p_appointment_id uuid)
returns public.appointment_requests
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_request public.appointment_requests%rowtype;
  v_next integer;
begin
  select * into v_request from public.appointment_requests
    where id = p_appointment_id;
  if not found or not public.is_active_staff(v_request.institution_name) then
    raise exception 'You are not authorized to manage this appointment.';
  end if;
  perform 1 from public.appointment_slots
    where id = v_request.slot_id and status = 'published' for update;
  if not found then raise exception 'The institution has closed this slot.'; end if;
  select * into v_request from public.appointment_requests
    where id = p_appointment_id for update;
  if v_request.status <> 'Pending' then raise exception 'This request is no longer pending.'; end if;
  insert into private.appointment_token_sequences as seq
    (institution_name, location, visit_date, last_issued_token)
    values (v_request.institution_name, v_request.location, v_request.visit_date, 1)
  on conflict (institution_name, location, visit_date)
    do update set last_issued_token = seq.last_issued_token + 1
  returning last_issued_token into v_next;
  update public.appointment_requests set status = 'Booked', token_no = v_next,
      decline_reason = '' where id = p_appointment_id returning * into v_request;
  return v_request;
end;
$$;
grant execute on function public.staff_accept_appointment(uuid) to authenticated;

create or replace function public.staff_decline_appointment(p_appointment_id uuid, p_reason text)
returns void
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare v_request public.appointment_requests%rowtype;
begin
  select * into v_request from public.appointment_requests
    where id = p_appointment_id for update;
  if not found or not public.is_active_staff(v_request.institution_name) then
    raise exception 'You are not authorized to manage this appointment.';
  end if;
  if v_request.status <> 'Pending' then raise exception 'This request is no longer pending.'; end if;
  update public.appointment_requests set status = 'Declined', token_no = null,
    decline_reason = left(coalesce(nullif(trim(p_reason), ''), 'Please choose another appointment slot.'), 500)
    where id = p_appointment_id;
end;
$$;
grant execute on function public.staff_decline_appointment(uuid, text) to authenticated;

create or replace function public.customer_cancel_appointment(p_appointment_id uuid)
returns void
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
begin
  update public.appointment_requests set status = 'Cancelled', token_no = null
  where id = p_appointment_id and customer_id = auth.uid()
    and status in ('Pending', 'Booked', 'Declined');
  if not found then raise exception 'Appointment cannot be cancelled.'; end if;
end;
$$;
grant execute on function public.customer_cancel_appointment(uuid) to authenticated;

create or replace function public.customer_reschedule_appointment(
  p_appointment_id uuid, p_new_slot_id uuid,
  p_customer_name text, p_customer_note text default ''
)
returns public.appointment_requests
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_old public.appointment_requests%rowtype;
  v_new public.appointment_requests%rowtype;
begin
  select * into v_old from public.appointment_requests
    where id = p_appointment_id and customer_id = auth.uid() for update;
  if not found or v_old.status not in ('Pending', 'Booked', 'Declined') then
    raise exception 'This appointment cannot be rescheduled.';
  end if;
  v_new := public.request_appointment(p_new_slot_id, p_customer_name, p_customer_note);
  update public.appointment_requests set status = 'Cancelled', token_no = null
    where id = p_appointment_id;
  return v_new;
end;
$$;
grant execute on function public.customer_reschedule_appointment(uuid, uuid, text, text) to authenticated;

create or replace function public.staff_update_appointment_status(
  p_appointment_id uuid, p_status text
)
returns void
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare v_request public.appointment_requests%rowtype;
begin
  if p_status not in ('Arrived', 'Called to counter', 'Completed') then
    raise exception 'Invalid queue status.';
  end if;
  select * into v_request from public.appointment_requests
    where id = p_appointment_id for update;
  if not found or not public.is_active_staff(v_request.institution_name) then
    raise exception 'You are not authorized to manage this appointment.';
  end if;
  if not ((v_request.status = 'Booked' and p_status = 'Arrived') or
          (v_request.status = 'Arrived' and p_status = 'Called to counter') or
          (v_request.status = 'Called to counter' and p_status = 'Completed')) then
    raise exception 'Invalid appointment status transition.';
  end if;
  update public.appointment_requests set status = p_status where id = p_appointment_id;
end;
$$;
grant execute on function public.staff_update_appointment_status(uuid, text) to authenticated;

create or replace function public.staff_update_slot_capacity(p_slot_id uuid, p_capacity integer)
returns void
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_slot public.appointment_slots%rowtype;
  v_held integer;
begin
  if p_capacity not between 1 and 200 then raise exception 'Capacity must be from 1 to 200.'; end if;
  select * into v_slot from public.appointment_slots where id = p_slot_id for update;
  if not found or not public.is_active_staff(v_slot.institution_name) then
    raise exception 'You are not authorized to update this slot.';
  end if;
  select count(*)::integer into v_held from public.appointment_requests
    where slot_id = p_slot_id and status not in ('Cancelled', 'Declined');
  if p_capacity < v_held then
    raise exception 'Capacity cannot be lower than the number of active requests.';
  end if;
  update public.appointment_slots set capacity = p_capacity where id = p_slot_id;
end;
$$;

create or replace function public.staff_cancel_slot(p_slot_id uuid)
returns void
language plpgsql security definer
set search_path = public, auth, pg_temp
as $$
declare v_slot public.appointment_slots%rowtype;
begin
  select * into v_slot from public.appointment_slots where id = p_slot_id for update;
  if not found or not public.is_active_staff(v_slot.institution_name) then
    raise exception 'You are not authorized to close this slot.';
  end if;
  update public.appointment_slots set status = 'cancelled' where id = p_slot_id;
  update public.appointment_requests set status = 'Declined', token_no = null,
    decline_reason = 'The institution has closed this appointment slot. Please choose another time.'
    where slot_id = p_slot_id and status = 'Pending';
end;
$$;

-- Restrict callable functions to the roles that need them.
revoke all on function public.is_active_staff(text) from public;
grant execute on function public.is_active_staff(text) to anon, authenticated;
revoke all on function public.open_slot_counts() from public;
grant execute on function public.open_slot_counts() to anon, authenticated;
revoke all on function public.request_appointment(uuid, text, text) from public, anon;
grant execute on function public.request_appointment(uuid, text, text) to authenticated;
revoke all on function public.staff_accept_appointment(uuid) from public, anon;
grant execute on function public.staff_accept_appointment(uuid) to authenticated;
revoke all on function public.staff_decline_appointment(uuid, text) from public, anon;
grant execute on function public.staff_decline_appointment(uuid, text) to authenticated;
revoke all on function public.customer_cancel_appointment(uuid) from public, anon;
grant execute on function public.customer_cancel_appointment(uuid) to authenticated;
revoke all on function public.customer_reschedule_appointment(uuid, uuid, text, text) from public, anon;
grant execute on function public.customer_reschedule_appointment(uuid, uuid, text, text) to authenticated;
revoke all on function public.staff_update_appointment_status(uuid, text) from public, anon;
grant execute on function public.staff_update_appointment_status(uuid, text) to authenticated;

-- Staff may change only capacity or publication status after slot creation.
revoke update on public.appointment_slots from authenticated;
revoke all on function public.staff_update_slot_capacity(uuid, integer) from public, anon;
grant execute on function public.staff_update_slot_capacity(uuid, integer) to authenticated;
revoke all on function public.staff_cancel_slot(uuid) from public, anon;
grant execute on function public.staff_cancel_slot(uuid) to authenticated;
