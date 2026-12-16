alter table public.braking_events
  add column if not exists is_dangerous boolean not null default false;

update public.braking_events set is_dangerous = false where is_dangerous is null;
alter table public.braking_events
  alter column is_dangerous set default false,
  alter column is_dangerous set not null;

create index if not exists braking_events_vehicle_timestamp_idx
  on public.braking_events (vehicle_id, "timestamp" desc);

create or replace function public.register_braking_event(
  p_event jsonb,
  p_trip_id text
) returns jsonb
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_event public.braking_events%rowtype;
  v_message public.chat_messages%rowtype;
  v_previous timestamptz;
  v_now timestamptz;
  v_result jsonb;
begin
  if nullif(p_event->>'vehicle_id', '') is null or nullif(p_trip_id, '') is null then
    raise exception 'Se requieren vehículo y traslado';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(p_event->>'vehicle_id', 0));
  v_now := clock_timestamp();
  select "timestamp" into v_previous
  from public.braking_events
  where vehicle_id::text = p_event->>'vehicle_id'
  order by "timestamp" desc
  limit 1;

  v_event := jsonb_populate_record(
    null::public.braking_events,
    p_event || jsonb_build_object(
      'timestamp', v_now,
      'is_dangerous', v_previous is not null
        and v_previous <= v_now
        and v_now - v_previous < interval '60 seconds'
    )
  );
  insert into public.braking_events
    (id, vehicle_id, deceleration_ms2, latitude, longitude, severity,
     "timestamp", is_simulated, is_dangerous)
  values
    (v_event.id, v_event.vehicle_id, v_event.deceleration_ms2,
     v_event.latitude, v_event.longitude, v_event.severity,
     v_event."timestamp", v_event.is_simulated, v_event.is_dangerous)
  returning to_jsonb(braking_events) into v_result;

  if v_event.is_dangerous then
    v_message := jsonb_populate_record(
      null::public.chat_messages,
      jsonb_build_object(
        'id', v_event.id,
        'trip_id', p_trip_id,
        'sender_id', 'system',
        'sender_role', 'system',
        'content', 'Alerta: frenazos consecutivos en menos de 60 segundos.',
        'timestamp', v_now
      )
    );
    insert into public.chat_messages
      (id, trip_id, sender_id, sender_role, content, "timestamp")
    values
      (v_message.id, v_message.trip_id, v_message.sender_id,
       v_message.sender_role, v_message.content, v_message."timestamp");
  end if;

  return v_result;
end;
$$;
