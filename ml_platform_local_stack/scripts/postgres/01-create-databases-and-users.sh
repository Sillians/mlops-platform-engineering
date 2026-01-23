# #!/bin/bash
# set -e

# create_db_and_user () {
#   local db=$1
#   local user=$2
#   local password=$3

#   echo "Creating database '$db' and user '$user'"

#   psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
#     DO \$\$
#     BEGIN
#       IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$user') THEN
#         CREATE ROLE $user LOGIN PASSWORD '$password';
#       END IF;
#     END
#     \$\$;

#     CREATE DATABASE $db OWNER $user;

#     GRANT ALL PRIVILEGES ON DATABASE $db TO $user;
# EOSQL
# }

# create_db_and_user "$POSTGRES_USER" "$POSTGRES_PASSWORD" "$POSTGRES_DB"
# create_db_and_user "$APP_DB" "$APP_USER" "$APP_PASSWORD"
# create_db_and_user "$MLFLOW_DB" "$MLFLOW_USER" "$MLFLOW_PASSWORD"
# create_db_and_user "$FEAST_DB" "$FEAST_USER" "$FEAST_PASSWORD"
# create_db_and_user "$PREFECT_DB" "$PREFECT_USER" "$PREFECT_PASSWORD"





# scripts 2
#!/bin/bash
set -e

echo "Initializing databases, users, and schemas..."

create_db_user_schema () {
  local db=$1
  local user=$2
  local password=$3
  local schema=$4

  echo "Setting up $db ($user / $schema)"

  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
    DO \$\$
    BEGIN
      IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$user') THEN
        CREATE ROLE $user LOGIN PASSWORD '$password';
      END IF;
    END
    \$\$;

    CREATE DATABASE $db OWNER $user;
EOSQL

  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" <<-EOSQL
    CREATE SCHEMA IF NOT EXISTS $schema AUTHORIZATION $user;

    ALTER ROLE $user SET search_path = $schema, public;

    GRANT ALL ON SCHEMA $schema TO $user;
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA $schema TO $user;
    GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA $schema TO $user;

    ALTER DEFAULT PRIVILEGES IN SCHEMA $schema
      GRANT ALL ON TABLES TO $user;
EOSQL
}
create_db_user_schema "$APP_DB"     "$APP_USER"     "$APP_PASSWORD"     "app_schema"
create_db_user_schema "$MLFLOW_DB"  "$MLFLOW_USER"  "$MLFLOW_PASSWORD"  "mlflow_schema"
create_db_user_schema "$FEAST_DB"   "$FEAST_USER"   "$FEAST_PASSWORD"   "feast_schema"
create_db_user_schema "$PREFECT_DB" "$PREFECT_USER" "$PREFECT_PASSWORD" "prefect_schema"

echo "Postgres initialization completed."
