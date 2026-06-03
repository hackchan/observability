# 💾 NodeOldSpaceHighUsage – Uso Alto de Memoria (Old Space)

## Qué significa
El heap old space supera el 90% de uso de forma sostenida.
Existe riesgo de GC excesivo o OOM.

## Impacto
- Latencia elevada
- Posible caída de la aplicación

## Diagnóstico
- Ver evolución del uso de memoria
- Revisar GC Major
- Buscar crecimiento continuo (leaks)

## Mitigación
- Reinicio controlado si es crítico
- Reducir caches sin TTL
- Optimizar estructuras en memoria

## Prevención
- Auditoría periódica de memoria
- Límites de tamaño en datos