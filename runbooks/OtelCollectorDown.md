# 🔌 OtelCollectorDown – OpenTelemetry Collector Caído

## Qué significa
Prometheus no puede recopilar métricas ni trazas.
Se pierde visibilidad del sistema.

## Impacto
- Observabilidad degradada
- Imposibilidad de diagnóstico

## Diagnóstico
- Ver estado del contenedor
- Revisar logs del collector
- Verificar puertos y recursos

## Mitigación
- Reiniciar el collector
- Ajustar recursos (CPU / memoria)

## Prevención
- Supervisar uso del collector
- Mantener versión estable
``