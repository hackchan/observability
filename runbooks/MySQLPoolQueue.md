# MySQLPoolQueue – Requests en cola

## 📌 Alerta
**MySQLPoolQueueSustained**  
Hay peticiones esperando conexión a la base de datos MySQL de forma sostenida.

---

## 🚨 Qué significa esta alerta

El pool de conexiones MySQL ha alcanzado su `connectionLimit` y las nuevas peticiones
están quedando **en cola** (`queuedRequests > 0`).

Esto **no rompe la aplicación**, pero **incrementa la latencia** de forma progresiva.

---

## 🧠 Impacto esperado en el sistema

- Aumento de latencia P95 / P99
- Posible degradación de SLO de latencia
- Eventualmente timeouts o errores 5xx
- No hay crash inmediato (cola infinita), pero sí degradación severa

---

## 🔍 Diagnóstico rápido (orden recomendado)

### 1️⃣ Ver la métrica de cola
```promql
db_pool_queued_requests