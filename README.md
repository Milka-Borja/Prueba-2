# traslado_autos_app

A new Flutter project.

## Selección de rol

La pantalla inicial permite entrar como conductor o supervisor sin iniciar
sesión. El botón **Salir** regresa a la selección y detiene las suscripciones
activas del rol. Desde conductor se puede abrir el simulador y cambiar entre
el sensor real y el simulado. Ambos usan la última posición GPS recibida; sin
posición no se registra el frenazo.

## Frenazos y Supabase

La URL y la clave publicable de Supabase tienen valores predeterminados.
Para usar otro proyecto, proporciona `--dart-define=SUPABASE_URL=...` y
`--dart-define=SUPABASE_ANON_KEY=...` al ejecutar o compilar Flutter. La clave
publicable no protege los datos por sí sola; configura las políticas RLS.

Antes de ejecutar esta funcionalidad, aplica la migración
`supabase/migrations/20261216150000_register_braking_event.sql` a la base
Supabase existente. Las tablas `braking_events` y `chat_messages` deben existir,
admitir las columnas usadas por la aplicación y permitir `system` en
`sender_role` y `sender_id`. La función usa los permisos y políticas RLS del
cliente: este necesita consultar e insertar frenazos e insertar mensajes.
Supabase Realtime debe estar habilitado para ambas tablas.
En una base de pruebas compatible, el script transaccional
`supabase/tests/register_braking_event.sql` verifica el primer frenazo, uno
antes de 60 segundos y otro después, además del mensaje y la posición. Si hay
claves foráneas, configura identificadores de prueba válidos antes de usarlo.

La función registra el evento y el mensaje de sistema en una sola transacción,
usando el reloj del servidor y el evento anterior del mismo vehículo. Un
intervalo menor de 60 segundos es peligroso; uno de 60 segundos o más no lo
es. El supervisor ve un aviso para el último evento peligroso.

El sensor usa la magnitud de aceleración lineal, con una zona muerta de
0.2 m/s² y un umbral de 4.5 m/s². Un episodio sostenido genera un solo evento
hasta que la lectura baja del umbral. Esta aproximación no determina la
dirección del movimiento y puede confundir aceleraciones o sacudidas con
frenazos; requiere calibración y no sustituye un sistema de seguridad.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
