# 🧠 NodeEventLoopSaturation – Event Loop Saturado

## Qué significa
Node.js está ocupado más del 90% del tiempo.
Puede provocar latencias altas y timeouts.

## Impacto
- Lentitud general
- Respuestas inconsistentes

## Diagnóstico
- Ver utilización del Event Loop
- Ver latencia y RPS
- Ver consumo de CPU

## Mitigación
- Reducir concurrencia
- Mover tareas pesadas a workers
- Optimizar código síncrono

## Prevención
- Evitar CPU intensiva en handlers
- Monitorear tendencias de uso