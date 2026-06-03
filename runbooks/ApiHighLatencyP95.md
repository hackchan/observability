# ⏱️ ApiHighLatencyP95 – Latencia Alta (P95)

## Qué significa
El 95% de las solicitudes tarda más de 1 segundo.
La API responde lentamente aunque no haya errores.

## Impacto
- Mala experiencia de usuario
- Riesgo de timeouts y errores secundarios

## Confirmación
- Latencia P95 > 1000 ms
- Comparar con volumen de tráfico (RPS)

## Diagnóstico
1. Revisar Event Loop Utilization
2. Revisar Event Loop Delay P99
3. Revisar GC Major
4. Analizar trazas lentas en Tempo

## Mitigación
- Optimizar código síncrono
- Reducir payloads
- Ajustar timeouts
- Revisar dependencias externas

## Escalado
Escalar si:
- La latencia se mantiene > 30 minutos
- Impacta horas pico

## Prevención
- Definir SLOs claros de latencia
- Evitar operaciones bloqueantes en request
``