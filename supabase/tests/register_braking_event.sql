-- Ejecutar únicamente en una base de pruebas después de aplicar la migración.
begin;

do $$
declare
  v_base bigint := (extract(epoch from clock_timestamp()) * 1000000)::bigint;
  v_vehicle text := 'test-braking-' || v_base;
  v_trip text := 'test-trip';
  v_payload jsonb;
  v_first jsonb;
  v_second jsonb;
  v_third jsonb;
  v_messages integer;
begin
  v_payload := jsonb_build_object(
    'id', v_base::text,
    'vehicle_id', v_vehicle,
    'deceleration_ms2', 5,
    'latitude', 12.5,
    'longitude', -20.5,
    'severity', 'moderate',
    'timestamp', clock_timestamp(),
    'is_simulated', true
  );
  v_first := public.register_braking_event(v_payload, v_trip);
  if (v_first->>'is_dangerous')::boolean then
    raise exception 'El primer frenazo no debe ser peligroso';
  end if;

  update public.braking_events
  set "timestamp" = clock_timestamp() - interval '59 seconds'
  where id::text = v_base::text;
  v_second := public.register_braking_event(
    v_payload || jsonb_build_object('id', (v_base + 1)::text), v_trip
  );
  if not (v_second->>'is_dangerous')::boolean then
    raise exception 'Un segundo frenazo antes de 60 segundos debe ser peligroso';
  end if;

  update public.braking_events
  set "timestamp" = clock_timestamp() - interval '61 seconds'
  where vehicle_id::text = v_vehicle;
  v_third := public.register_braking_event(
    v_payload || jsonb_build_object('id', (v_base + 2)::text), v_trip
  );
  if (v_third->>'is_dangerous')::boolean then
    raise exception 'Un frenazo después de 60 segundos no debe ser peligroso';
  end if;
  if (v_third->>'latitude')::numeric <> 12.5
     or (v_third->>'longitude')::numeric <> -20.5 then
    raise exception 'La posición no se guardó correctamente';
  end if;

  select count(*) into v_messages
  from public.chat_messages
  where id::text in (v_base::text, (v_base + 1)::text, (v_base + 2)::text)
    and sender_role::text = 'system'
    and trip_id::text = v_trip;
  if v_messages <> 1 then
    raise exception 'Debe existir exactamente un mensaje del sistema';
  end if;
end;
$$;

rollback;
