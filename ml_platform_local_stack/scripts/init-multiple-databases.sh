# #!/bin/bash

# set -e
# set -u

# # Use the default postgres user if POSTGRES_USER is unset
# USER="${POSTGRES_USER:-postgres}"

# if [ -n "$POSTGRES_MULTIPLE_DATABASES" ]; then
#     echo "Multiple database creation requested: $POSTGRES_MULTIPLE_DATABASES"
#     # Split by comma
#     for db in ${POSTGRES_MULTIPLE_DATABASES//,/ }; do
#         echo "  Creating database: $db"
#         psql -v ON_ERROR_STOP=1 --username "$USER" --dbname "postgres" <<-EOSQL
#             CREATE DATABASE $db;
#             GRANT ALL PRIVILEGES ON DATABASE $db TO $USER;
# EOSQL
#     done
#     echo "Multiple databases created"
# fi





#!/bin/bash

set -e
set -u

# Use the default postgres user if POSTGRES_USER is unset
USER="${POSTGRES_USER:-postgres}"
# Single source of truth for schemas
SCHEMAS="app_schema,mlflow_schema,feast_schema"

# Function to create a database only if it doesn't exist
create_db_if_not_exists() {
    local db=$1
    echo "Checking database: $db"
    
    # Check if database exists
    local EXISTS=$(psql -tAc "SELECT 1 FROM pg_database WHERE datname='$db'" --username "$USER" --dbname "postgres")
    
    if [ "$EXISTS" != "1" ]; then
        echo "  Creating database '$db'..."
        psql -v ON_ERROR_STOP=1 --username "$USER" --dbname "postgres" <<-EOSQL
            CREATE DATABASE $db;
EOSQL
    else
        echo "  Database '$db' already exists. Skipping creation."
    fi
}

# Function to create schemas inside a specific database
create_schemas_in_db() {
    local db=$1
    echo "  Configuring schemas for database: $db"
    
    for schema in ${SCHEMAS//,/ }; do
        echo "    Ensuring schema '$schema' exists in '$db'..."
        psql -v ON_ERROR_STOP=1 --username "$USER" --dbname "$db" <<-EOSQL
            CREATE SCHEMA IF NOT EXISTS $schema AUTHORIZATION $USER;
            GRANT ALL ON SCHEMA $schema TO $USER;
EOSQL
    done
}

# Main Execution Logic
if [ -n "$POSTGRES_MULTIPLE_DATABASES" ]; then
    echo "Starting Database and Schema initialization..."
    
    for db in ${POSTGRES_MULTIPLE_DATABASES//,/ }; do
        create_db_if_not_exists "$db"
        create_schemas_in_db "$db"
    done
    
    echo "All databases and schemas are ready."
fi