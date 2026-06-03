# 🧹 NodeMajorGCPressure – Presión Alta de GC Major

## Qué significa
GC Major consume demasiado tiempo del CPU.
Impacta directamente la latencia.

## Impacto
- Respuestas lentas
- Event Loop inestable

## Diagnóstico
- Revisar duración del GC Major
- Correlacionar con latencia
- Revisar creación excesiva de objetos

## Mitigación
- Reducir allocation en hot paths
- Optimizar serialización
- Simplificar estructuras

## Prevención
- Buenas prácticas de memoria
- Revisión de logs y métricas