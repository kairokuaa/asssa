# Environment Configuration

## Docker Environment Variables

### Current Configuration

```yaml
# docker-compose.yml settings
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
NODE_ENV=production
WEBHOOK_URL=http://localhost:5678/
GENERIC_TIMEZONE=Asia/Jakarta
N8N_LOG_LEVEL=info
```

### Available Environment Variables

#### Basic Configuration

- `N8N_HOST`: Hostname untuk n8n (default: localhost)
- `N8N_PORT`: Port untuk n8n (default: 5678)
- `N8N_PROTOCOL`: Protocol http/https (default: http)
- `WEBHOOK_URL`: Base URL untuk webhooks
- `NODE_ENV`: Environment mode (production/development)

#### Localization

- `GENERIC_TIMEZONE`: Timezone setting (Asia/Jakarta, UTC, dll)
- `N8N_DEFAULT_LOCALE`: Default language (en, id, dll)

#### Logging & Monitoring

- `N8N_LOG_LEVEL`: Log level (error, warn, info, debug)
- `N8N_DIAGNOSTICS_ENABLED`: Enable diagnostics (true/false)

#### Features

- `N8N_PERSONALIZATION_ENABLED`: Enable personalization (true/false)
- `N8N_HIRING_BANNER_ENABLED`: Show hiring banner (true/false)
- `N8N_DISABLE_UI`: Disable UI untuk headless mode (true/false)

#### Security

- `N8N_BASIC_AUTH_ACTIVE`: Enable basic auth (true/false)
- `N8N_BASIC_AUTH_USER`: Basic auth username
- `N8N_BASIC_AUTH_PASSWORD`: Basic auth password

#### Database (for production)

- `DB_TYPE`: Database type (postgresdb, mysqldb, sqlite)
- `DB_POSTGRESDB_HOST`: PostgreSQL host
- `DB_POSTGRESDB_PORT`: PostgreSQL port
- `DB_POSTGRESDB_DATABASE`: Database name
- `DB_POSTGRESDB_USER`: Database user
- `DB_POSTGRESDB_PASSWORD`: Database password

## Redis Configuration (Optional)

Untuk performance yang lebih baik, aktifkan Redis:

```yaml
# Uncomment redis service di docker-compose.yml
redis:
  image: redis:7-alpine
  container_name: n8n_redis
  restart: unless-stopped
  ports:
    - "6379:6379"
  volumes:
    - redis_data:/data

# Add to n8n environment
- N8N_REDIS_HOST=redis
- N8N_REDIS_PORT=6379
- N8N_REDIS_PASSWORD=your_redis_password
```

## Custom Docker Configuration

### Memory Limits

```yaml
services:
  n8n:
    deploy:
      resources:
        limits:
          memory: 2G
        reservations:
          memory: 512M
```

### Custom Network

```yaml
networks:
  n8n_network:
    driver: bridge

services:
  n8n:
    networks:
      - n8n_network
```

### SSL/HTTPS Setup

```yaml
# For production with SSL
environment:
  - N8N_PROTOCOL=https
  - N8N_HOST=your-domain.com
  - WEBHOOK_URL=https://your-domain.com/
volumes:
  - ./ssl:/etc/ssl/certs
```

## Development vs Production

### Development Setup

```yaml
environment:
  - NODE_ENV=development
  - N8N_LOG_LEVEL=debug
  - N8N_DIAGNOSTICS_ENABLED=true
  - N8N_DISABLE_PRODUCTION_MAIN_PROCESS=true
```

### Production Setup

```yaml
environment:
  - NODE_ENV=production
  - N8N_LOG_LEVEL=warn
  - N8N_DIAGNOSTICS_ENABLED=false
  - N8N_PERSONALIZATION_ENABLED=false
  - N8N_HIRING_BANNER_ENABLED=false
  # Add database config
  - DB_TYPE=postgresdb
  - DB_POSTGRESDB_HOST=postgres
  # Add Redis
  - N8N_REDIS_HOST=redis
```

## Volumes Explained

### Data Persistence

```yaml
volumes:
  - ./n8n_data:/home/node/.n8n # All n8n data
  - ./workflows:/home/node/.n8n/workflows # Workflow files
  - ./credentials:/home/node/.n8n/credentials # Credential files
```

### Custom Nodes

```yaml
volumes:
  - ./custom_nodes:/home/node/.n8n/custom # Custom node modules
```

### Backup Strategy

```powershell
# Backup n8n data
docker-compose stop
Copy-Item -Recurse ./n8n_data ./backup/n8n_data_$(Get-Date -Format "yyyy-MM-dd")
docker-compose start
```

## Health Checks

### Built-in Health Check

```yaml
healthcheck:
  test:
    [
      "CMD",
      "wget",
      "--quiet",
      "--tries=1",
      "--spider",
      "http://localhost:5678/healthz",
    ]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 40s
```

### Custom Health Check Script

```powershell
# health-check.ps1
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5678/healthz" -TimeoutSec 5
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ n8n is healthy" -ForegroundColor Green
        exit 0
    }
} catch {
    Write-Host "✗ n8n health check failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
```
