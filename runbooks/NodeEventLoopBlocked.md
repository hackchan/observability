# 🧠 NodeEventLoopBlocked – Event Loop Bloqueado

## Qué significa
El Event Loop presenta pausas prolongadas (delay alto).
Generalmente asociado a GC o código bloqueante.

## Impacto
- Picos de latencia
- Comportamiento errático

## Diagnóstico
- Revisar delay P99 del Event Loop
- Correlacionar con GC Major
- Identificar endpoints lentos en trazas

## Mitigación
- Reducir asignaciones innecesarias
- Eliminar I/O síncrono
- Ajustar tamaño de payloads

## Prevención
- Buen diseño de memoria
- Benchmarking periódicos