# Runbook: PostgreSQL Pool High Utilization

## Síntomas

- `api_db_pool_active_connections` / `api_db_pool_connection_limit` > 90%
- `api_db_pool_queued_requests` aumentando
-HTTP 5xx por timeouts de base de datos

## Diagnóstico

```bash
# Ver utilización del pool (debería ser < 80%)
curl -s 'http://localhost:9090/api/v1/query?query=100*api_db_pool_active_connections/api_db_pool_connection_limit' | jq

# Ver requests en cola
curl -s 'http://localhost:9090/api/v1/query?query=api_db_pool_queued_requests' | jq
```

## Causas comunes

| Causa | Indicador | Solución |
|-------|-----------|----------|
| Pool subdimensionado | utilization > 90% | Aumentar `DB_MAX_POOL_SIZE` |
| Conexiones no liberadas | many idle in transaction | Revisar código, ensure finally/using |
| Too many concurrent requests | RPS muy alto | Rate limiting / queue |
| Pgbouncer límite | conexiones a postgres = max | Aumentar `MAX_DB_CONNECTIONS` |

## Verificar conexiones en PostgreSQL

```sql
-- Ver todas las conexiones activas
SELECT count(*), state
FROM pg_stat_activity
WHERE datname = 'api_db'
GROUP BY state;

-- Ver duración de queries idle en transacción
SELECT pid, now() - pg_stat_activity.query_start AS duration, query
FROM pg_stat_activity
WHERE state = 'idle in transaction'
AND now() - pg_stat_activity.query_start > interval '5 minutes';
```

## Acciones inmediatas

1. **Escalar pool temporalmente**
   ```bash
   # En .env
   DB_MAX_POOL_SIZE=100  # (antes 50)
   # restart app
   ```

2. **Ver queries bloqueados**
   ```sql
   SELECT * FROM pg_blocking_pids(<pid>);
   ```

3. **Revisarlong-running transactions**
   ```sql
   SELECT pid, usename, query, state, wait_event_type
   FROM pg_stat_activity
   WHERE state = 'active'
   AND query_start < now() - interval '1 minute';
   ```

4. **Si hay many idle in transaction:**
   - Restart app (limpia conexiones huérfanas)
   - Revisar código que no hace commit/rollback

## Thresholds

| Métrica | Warning | Critical |
|---------|---------|----------|
| Pool utilization | > 80% | > 95% |
| Queued requests | > 5 | > 20 |
| Idle in transaction > 5min | > 0 | > 5 |

## Preventive

- Monitorear con dashboard (alertas en > 80%)
- Configurar `DB_QUEUE_LIMIT` para reject en lugar de esperar infinite
- Usar connection pooling correcto (no crear conexiones manually)
- Verificar queries no hold connections por mucho tiempo

## Contacto

- DBA: @dba-team
- Backend: @backend-team