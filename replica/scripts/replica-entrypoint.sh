#!/bin/bash
set -e

# Substitute environment variables in the SQL template
sed -e "s|\${MYSQL_USER_REPLICATION_USER}|$MYSQL_USER_REPLICATION_USER|g" \
    -e "s|\${MYSQL_USER_REPLICATION_PASSWORD}|$MYSQL_USER_REPLICATION_PASSWORD|g" \
    /replica/conf/setup_replication_replica.sql.template > /docker-entrypoint-initdb.d/setup_replication_replica.sql

# Start MySQL
exec docker-entrypoint.sh mysqld

