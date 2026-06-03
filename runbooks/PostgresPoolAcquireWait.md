# Runbook: PostgreSQL Pool Acquire Wait

## Síntomas

- `api_db_pool_acquire_wait_ms` (P95/P99) elevado
- Queries tardan más de lo normal
- Timeouts en la aplicación

## Diagnóstico

```bash
# Ver tiempo de espera actual
curl -s 'http://localhost:9090/api/v1/query?query=histogram_quantile(0.95,sum by(le)(rate(api_db_pool_acquire_wait_ms_milliseconds_bucket[5m])))' | jq

# Ver conexiones activas vs límite
curl -s 'http://localhost:9090/api/v1/query?query=api_db_pool_active_connections' | jq
curl -s 'http://localhost:9090/api/v1/query?query=api_db_pool_connection_limit' | jq
```

## Causas comunes

| Causa | Indicador | Solución |
|-------|-----------|----------|
| Pool demasiado pequeño | `active` ≈ `limit` | Aumentar `DB_MAX_POOL_SIZE` |
| Query lento | `acquire` bajo pero respuesta alta | Optimizar queries / agregar índices |
| Alta carga | `queued` > 0 persistent | Escalar réplicas / reducir carga |
| Pgbouncer saturado | conexiones desde app = max | Aumentar `MAX_DB_CONNECTIONS` en pgbouncer |

## Acciones inmediatas

1. **Verificar pool actual**
   ```bash
   # En postgres:
   SELECT count(*) FROM pg_stat_activity WHERE datname = 'api_db';
   ```

2. **Ver queries lentos**
   ```bash
   # En postgres:
   SELECT query, state, wait_event_type, duration
   FROM pg_stat_activity
   WHERE state != 'idle'
   ORDER BY duration DESC
   LIMIT 10;
   ```

3. **Si pool saturado:**
   - Aumentar `DB_MAX_POOL_SIZE` temporalmente
   - Restart del app para limpiar conexiones huérfanas

4. **Si queries lentos:**
   - Revisar slow queries en logs
   - Agregar índices si falta
   - Considerar optimizar el query

## Thresholds

| Métrica | Warning | Critical |
|---------|---------|----------|
| Acquire P95 | > 50ms | > 200ms |
| Acquire P99 | > 100ms | > 500ms |
| Queued | > 0 | > 10 |

## Contacto

- DBA: @dba-team
- Backend: @backend-team