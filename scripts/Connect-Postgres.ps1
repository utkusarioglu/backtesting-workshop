$PgPassword = Get-Content .docker/docker-compose.dev.yml | yq '.services.backtesting-workshop-postgres.environment.POSTGRES_PASSWORD'
$Name = docker -c u-Boulanger container ls --format '{{.Names}}' | Select-String -Pattern '(?i)postgres$'
docker -c u-Boulanger exec -it $Name sh -c "PGPASSWORD=${PgPassword} psql -U postgres -d postgres"
