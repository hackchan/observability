# 🚨 ApiHighErrorRate – Errores HTTP 5xx

## Qué significa
La API está devolviendo errores HTTP 5xx de forma sostenida.
Los usuarios no pueden completar correctamente sus solicitudes.

## Impacto
- Fallos visibles para usuarios
- Integraciones y procesos dependientes afectados
- Riesgo de agotar el error budget (SLO de disponibilidad)

## Confirmación
Revisar en Grafana:
- Error rate 5xx
- Requests por segundo (RPS)
- Latencia P95

## Diagnóstico
1. Verificar si hubo despliegues recientes
2. Revisar alertas activas de Node.js
3. Consultar logs de la API (errores)
4. Revisar trazas con status 500 en Tempo

## Mitigación
- Rollback del último despliegue si aplica
- Deshabilitar funcionalidad problemática
- Ajustar timeouts / dependencias externas

## Escalado
Escalar al equipo backend si:
- El problema persiste más de 10–15 minutos
- Afecta funcionalidades críticas

## Prevención
- Añadir validaciones y tests al flujo que falló
- Mejorar manejo de errores internos
