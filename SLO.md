# 🎯 Service Level Objectives (SLO)

Este documento define los objetivos de nivel de servicio
para la API en producción.

## Servicio cubierto
- API Fastify
- Ambiente: Producción

---

## ✅ SLO de Disponibilidad

**Objetivo**
- 99.9% de las solicitudes deben responder sin errores 5xx
- Ventana: 30 días móviles

**SLI**
- Requests con status ≠ 5xx / total de requests

**Error Budget**
- 0.1% mensual

---

## ⏱️ SLO de Latencia

**Objetivo**
- 95% de las solicitudes deben responder en menos de 1 segundo
- Ventana: 30 días móviles

**SLI**
- Requests ≤ 1000 ms / total de requests

---

## 📌 Uso del Error Budget

- Si el servicio cumple SLO → se permite evolución funcional
- Si el error budget se agota → se prioriza estabilidad
- Los SLOs se revisan trimestralmente