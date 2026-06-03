# Observability


## 1. Runbooks (para TODAS tus alertas)
Te propongo un formato corto y accionable (lo que realmente se usa en on‑call):
Qué significa → Impacto → Confirmación → Diagnóstico → Mitigación → Escalado → Prevención.
Es la idea de “cada alerta debe tener runbook” y enlazarse con runbook_url. [prometheus...erator.com], [prometheus.io]
1.1 Runbook — ApiHighErrorRate (errores 5xx altos)
Señal: ApiHighErrorRate (errores 5xx > umbral sostenido).
Qué significa: el servicio está devolviendo errores de servidor de forma sostenida (impacto directo en usuarios).
Impacto típico

Usuarios no pueden completar operaciones.
Fallos en integraciones/downstream.
Riesgo de consumo rápido del “error budget” (ver SLOs más abajo).

Confirmación (2 min)
En Grafana/Prometheus:

Error rate 5xx:

```bash
sum(rate(api_http_server_duration_milliseconds_count{http_status_code=~"5.."}[5m]))
/
sum(rate(api_http_server_duration_milliseconds_count[5m]))
```

Volumen (RPS):

```bash
sum(rate(api_http_server_duration_milliseconds_count[1m]))
```

### Diagnóstico rápido (5–10 min)

¿Coincide con un despliegue/cambio? (si tienes pipeline, mira timestamp del despliegue).
¿Hay saturación de event loop / GC / memoria? (ver alertas Node).
Ir a logs en Loki filtrando service_name="api-fastify" y error.
Ir a Tempo: buscar trazas con http_status_code=500 (verás el endpoint y el span que falla).

Mitigación

Si hay cambio reciente: rollback o deshabilitar feature flag.
Si es dependencia externa: degradar funcionalidad / circuit breaker / timeouts.
Si es carga: limitar concurrencia / autoscaling (si aplica).

Escalado

Si afecta a usuarios y dura > 10–15 min: escalar a backend/infra.
Si es dependencia: escalar al owner de la dependencia.

Prevención

Añadir pruebas para el caso que rompe.
Añadir dashboards por status code y endpoint (en traces, no en métricas de alto cardinalidad).


## 1.2 Runbook — ApiHighLatencyP95 (latencia P95 alta)
Señal: P95 de latencia por encima del umbral (en tu caso, 1000 ms porque tu métrica está en milisegundos).
Qué significa: “los usuarios perciben lentitud” aunque no siempre haya errores.
Confirmación

P95:

```bash

histogram_quantile(
  0.95,
  sum by (le) (rate(api_http_server_duration_milliseconds_bucket[5m]))
)

```

RPS:

```bash

sum(rate(api_http_server_duration_milliseconds_count[1m]))

```

### Diagnóstico (orden recomendado)

Node Event Loop Utilization alto ⇒ CPU/bloqueo JS.
Event Loop Delay P99 alto ⇒ bloqueo (sync code, crypto, JSON grande, GC).
GC Major alto ⇒ presión de memoria/GC.
Tempo: abre trazas más lentas y mira el “span” dominante (DB, http outgoing, CPU).

Mitigación

Si es GC/memoria: revisar leaks, reducir allocation, limitar payloads.
Si es dependencia: timeouts más cortos + retries controlados.
Si es CPU: identificar endpoint (Tempo) y optimizar path caliente.

Escalado

Latencia sostenida > 30 min o degradación en horas pico ⇒ escalar.


## 1.3 Runbook — NodeEventLoopSaturation
Señal: api_nodejs_eventloop_utilization_ratio > 0.9.
Qué significa: Node está ocupado la mayor parte del tiempo ⇒ latencia y timeouts.
Confirmación

Utilización:

```bash
avg(api_nodejs_eventloop_utilization_ratio)

```

RPS + latencia en paralelo.

Causas típicas

CPU al 100% (código sync, parsing grande, crypto, compresión).
Demasiada concurrencia.
GC frecuente (mirar NodeMajorGCPressure).

Mitigación

Reducir concurrencia (p.ej. límites por ruta).
Mover trabajo pesado a worker threads/cola.
Cachear/optimizar loops calientes.


## 1.4 Runbook — NodeEventLoopBlocked
Señal: api_nodejs_eventloop_delay_p99_seconds > 0.2.
Qué significa: hay pausas en el event loop ⇒ picos de latencia.
Confirmación

Delay p99:

```bash
max(api_nodejs_eventloop_delay_p99_seconds)
```

Diagnóstico

Correlacionar con GC Major (si suben juntos, probable GC).
Revisar trazas lentas en Tempo y ver “gaps”.

Mitigación

Reducir allocations.
Evitar sync I/O y CPU heavy en request thread.
Ajustar payloads, streaming.


## 1.5 Runbook — NodeOldSpaceHighUsage
Señal: Old space > 90% sostenido (tu ajuste es muy razonable).
Qué significa: riesgo de OOM / GC major intenso / degradación.
Confirmación

```bash

api_v8js_memory_heap_used_bytes{v8js_heap_space_name="old_space"}
/
api_v8js_memory_heap_limit_bytes{v8js_heap_space_name="old_space"}

```

Diagnóstico

¿Crecimiento monotónico? (posible fuga).
Ver GC major.
Revisar endpoints con alto allocation (traces + profiling si lo incorporas).

Mitigación

Reinicio controlado si está al borde (planificado, con guardias).
Buscar leaks: caches sin TTL, arrays crecientes, listeners, etc.
Subir --max-old-space-size solo como mitigación temporal.


## 1.6 Runbook — NodeMajorGCPressure
Señal: GC major consume > 0.2 s/s (impacta en latencia).
Confirmación

```bash

rate(api_v8js_gc_duration_seconds_sum{v8js_gc_type="major"}[5m])

```

Mitigación

Reducir objetos temporales en hot path.
Revisar logging excesivo/serialización.
Revisar buffers/payloads.

## 1.7 Runbook — OtelCollectorDown
Señal: up{job="otel-collector"} == 0.
Qué significa: te quedas ciego (sin métricas/traces/logs), y además puede afectar exportación.
Confirmación

up{job="otel-collector"} en Prometheus.
Revisar contenedor otel-collector (docker logs).

Mitigación

Restart del collector.
Revisar puertos 4317/4318/8889 y recursos (memoria/CPU).
Ver si Prometheus puede llegar al endpoint scrape.


## 1.8 Cómo “enganchar” estos runbooks a tus alertas (muy recomendable)
Añade en cada alerta:

runbook_url: ...
opcional dashboard_url: ...

Prometheus indica explícitamente que annotations sirven para info larga como runbooks. 
Y es una práctica recomendada exigir runbook_url en cada alerta. [prometheus.io] [prometheus...erator.com]

2) SLOs oficiales (latencia + disponibilidad) + “error budget”
Los SLOs son el “contrato interno” de calidad. El libro de Google SRE enfatiza que buenos SLOs permiten alertas accionables basadas en consumo de error budget, no en umbrales arbitrarios. [sre.google], [sre.google]

Recomendación inicial (ajústala cuando tengas baseline real):


Disponibilidad: 99.9% en 30 días (error budget 0.1%)
Latencia: 95% de requests < 1000 ms en 30 días

## .1 SLO de Disponibilidad (30 días)
SLI (indicador)
“proporción de requests no 5xx sobre total”

```bash


(
  sum(rate(api_http_server_duration_milliseconds_count{http_status_code!~"5.."}[30d]))
/
  sum(rate(api_http_server_duration_milliseconds_count[30d]))
)


```


Objetivo (SLO)

SLO: ≥ 0.999 (99.9%)
Error budget: 1 − 0.999 = 0.001 (0.1%) [sre.google]

Panel recomendado

Disponibilidad rolling 30d
Errores 5xx rate (5m/1h)


2.2 SLO de Latencia (30 días)
SLI (indicador)
“proporción de requests ≤ 1000 ms sobre total”

```bash



(
  sum(rate(api_http_server_duration_milliseconds_bucket{le="1000"}[30d]))
/
  sum(rate(api_http_server_duration_milliseconds_count[30d]))
)


```

Objetivo (SLO)

SLO: ≥ 0.95 (95% bajo 1s)


Nota: también puedes mantener P95 como métrica de referencia:

```bash


histogram_quantile(0.95, sum by (le) (rate(api_http_server_duration_milliseconds_bucket[30d])))

```

2.3 Alertas SLO “sin quemar” (burn‑rate, multi‑ventana)
El enfoque recomendado por Google SRE es alertar cuando estás quemando el error budget demasiado rápido. [sre.google], [docs.cloud...google.com]
Idea (simplificada):

ventana corta (peligro inmediato)
ventana larga (degradación sostenida)

Ejemplo conceptual de por qué: el objetivo es “evento significativo”, no cualquier pico. [sre.google]
Si te interesa, te puedo dejar reglas SLOFastBurn y SLOSlowBurn para disponibilidad basadas en tu métrica *_count (sin inventar cardinalidad por endpoint).

3) Cómo usar alertas SIN quemar al equipo (anti‑fatiga)
Aquí va un “playbook” de operación que funciona:
3.1 Regla #1: alertar por síntomas, no por “causas”

Síntomas: errores 5xx, latencia alta, servicio caído
Causas: CPU, memoria, GC… solo si llevan a impacto (en tu set, están bien porque correlacionan con latencia).
Esto es una best practice muy citada en guías de alerting. [compilenrun.com]

3.2 Severidades y canales (lo que realmente evita burnout)

critical/page: despierta a alguien (solo impacto usuario / pérdida de observabilidad)
warning: horario laboral / canal chat
info: digest (no interrumpe)

Grafana/Prometheus usan labels/annotations para routing y contexto. [grafana.com], [prometheus.io]
3.3 “for:” y anti‑flapping
Tu uso de for: es clave. Prometheus explica que evita disparos por picos y define estados “pending/firing”. 
Opcional pro: usa keep_firing_for si ves “flapping” (también documentado). [prometheus.io] [prometheus.io]
3.4 Cada alerta debe tener: owner + runbook + dashboard
Es literalmente lo que reduce MTTR:

labels: team=... service=...
annotations: runbook_url=... dashboard_url=... [prometheus.io], [prometheus...erator.com]

3.5 Política de error budget (la pieza cultural)
La política típica (Google SRE) dice: si el error budget se consume, se frena feature work y se prioriza fiabilidad; no es castigo, es decisión basada en datos. [sre.google]
3.6 Protocolo de atención (alineado con tu org)
En documentación interna ya aparece la necesidad de un “protocolo de atención” para alertas ante eventos críticos/umbrales. 
Esto encaja perfecto con runbooks + severidades + SLOs. [Plantilla...n cambio 1 | PowerPoint], [Plantilla...un cambio2 | PowerPoint]

4) Entregable práctico (para que lo uses ya)
Te dejo un “mínimo viable” para tu repositorio:
4.1 Estructura recomendada

runbooks/ApiHighErrorRate.md
runbooks/ApiHighLatencyP95.md
runbooks/NodeEventLoopSaturation.md
runbooks/NodeEventLoopBlocked.md
runbooks/NodeOldSpaceHighUsage.md
runbooks/NodeMajorGCPressure.md
runbooks/OtelCollectorDown.md
SLO.md (definición oficial)

Y en tus alertas:


annotations:
  runbook_url: "https://tu-wiki/runbooks/ApiHighErrorRate"
  dashboard_url: "https://tu-grafana/d/xxxx"
