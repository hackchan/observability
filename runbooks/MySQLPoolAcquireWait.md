Nombre de alerta
MySQLPoolAcquireWaitHighP95
MySQLPoolAcquireWaitCriticalP95

📌 Descripción
Esta alerta se dispara cuando el P95 del tiempo de espera para adquirir una conexión MySQL (db_pool_acquire_wait_ms) supera un umbral sostenido.
Esto indica que las solicitudes están tardando demasiado en conseguir una conexión del pool, por lo que la latencia de la API aumenta incluso antes de ejecutar la query.

⚠️ Con queueLimit = 0, la cola puede crecer sin error.
El impacto real ocurre cuando el tiempo de espera aumenta.


🚨 Severidades


SeveridadCondición
 
 WarningP95 > 500 ms durante 5 minutos
 CriticalP95 > 2000 ms durante 3 minutos

🩺 Síntomas observables

Aumento de latencia P95/P99 de la API
Requests lentas sin errores 5xx
Saturación del pool MySQL
Posible acumulación de requests en cola
Event Loop puede empezar a degradarse si la situación persiste


🔍 Validaciones iniciales (5‑10 minutos)
## Confirmar la alerta
En Prometheus o Grafana:

```js
histogram_quantile(
  0.95,
  sum by (le, service_name)(
    rate(api_db_pool_acquire_wait_ms_bucket[5m])
  )
)
```
Confirmar que el valor supera el umbral y no es un pico puntual.

## Ver estado del pool
Revisar:

pi_db_pool_active_connections
api_db_pool_connection_limit
api_db_pool_queued_requests

Interpretación:

active_connections ≈ connection_limit → pool saturado
queued_requests > 0 → esperado con cola infinita, no es fallo por sí solo

## Correlacionar con latencia HTTP
```js

histogram_quantile(
  0.95,
  sum by (le, service_name)(
    rate(api_http_server_duration_milliseconds_bucket[5m])
  )
)

```
Si suben ambas → impacto real al usuario.

# Revisar Event Loop (confirmar causa secundaria)


api_nodejs_eventloop_utilization_ratio
api_nodejs_eventloop_delay_p99_seconds

Event Loop alto puede amplificar el problema
Pero no suele ser la causa primaria de acquire wait alto


🧠 Causas más probables


Queries lentas o bloqueadas

Locks
Full table scans
Índices faltantes
Operaciones batch pesadas



Pool subdimensionado

connectionLimit insuficiente para el tráfico real
Picos concurrentes no previstos



Fugas de conexiones

Conexiones no liberadas
Transacciones largas
Uso incorrecto de getConnection()



Dependencias aguas abajo

MySQL lento por I/O, CPU o replication lag
Backups / mantenimiento concurrente




🛠️ Acciones recomendadas
✅ Acciones inmediatas (mitigación)

✅ Escalar vertical u horizontalmente el servicio (si aplica)
✅ Aumentar temporalmente connectionLimit (si MySQL lo soporta)
✅ Reducir tráfico (rate‑limit, feature flags)
✅ Cancelar jobs batch o procesos pesados


✅ Acciones correctivas (raíz)

🔍 Analizar queries lentas (slow query log)
🧱 Revisar índices
🧵 Verificar uso correcto del pool (release / await)
⏱️ Revisar acquireTimeout y tiempos de ejecución
📈 Ajustar tamaño del pool según carga real (load testing)


✅ Qué NO hacer
🚫 No aumentar indefinidamente el pool sin analizar MySQL
🚫 No ignorar la alerta solo porque “no hay errores 5xx”
🚫 No alertar solo por queued_requests con cola infinita

✅ Resolución
La alerta puede considerarse resuelta cuando:

✅ db_pool_acquire_wait_ms P95 vuelve a valores < 500 ms
✅ Latencia HTTP se normaliza
✅ Pool deja de operar continuamente al límite


📚 Métricas clave relacionadas

api_db_pool_acquire_wait_ms
api_db_pool_active_connections
api_db_pool_connection_limit
api_db_pool_queued_requests
api_http_server_duration_milliseconds
api_nodejs_eventloop_*


📎 Documentación relacionada

SLO.md
runbooks/MySQLPoolHighUtilization.md
runbooks/ApiHighLatencyP95.md


🧠 Nota final (importante)
Esta alerta es la señal principal de degradación real del pool MySQL.
Si se dispara junto a SLO de Latencia → prioridad máxima.
