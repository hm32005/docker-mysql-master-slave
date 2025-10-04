#!/bin/bash

docker-compose down -v
rm -rf ./source/data/*
rm -rf ./replica/data/*
docker-compose up --build -d

until docker exec mysql_source sh -c 'export MYSQL_PWD=111; mysql -u root -e ";"'
do
    echo "Waiting for mysql_source database connection..."
    sleep 4
done

# priv_stmt='CREATE USER "mydb_replica_user"@"%" IDENTIFIED BY "mydb_replica_pwd"; GRANT REPLICATION SLAVE ON *.* TO "mydb_replica_user"@"%"; FLUSH PRIVILEGES;'
# docker exec mysql_source sh -c "export MYSQL_PWD=111; mysql -u root -e '$priv_stmt'"

until docker-compose exec mysql_replica sh -c 'export MYSQL_PWD=111; mysql -u root -e ";"'
do
    echo "Waiting for mysql_replica database connection..."
    sleep 4
done

MS_STATUS=`docker exec mysql_source sh -c 'export MYSQL_PWD=111; mysql -u root -e "SHOW BINARY LOG STATUS"'`
CURRENT_LOG=`echo $MS_STATUS | awk '{print $6}'`
CURRENT_POS=`echo $MS_STATUS | awk '{print $7}'`

start_replica_stmt="CHANGE REPLICATION SOURCE TO SOURCE_HOST='mysql_source',SOURCE_USER='mydb_replica_user',SOURCE_PASSWORD='mydb_replica_pwd', SOURCE_AUTO_POSITION=1, GET_SOURCE_PUBLIC_KEY=1; START REPLICA;"

start_replica_cmd='export MYSQL_PWD=111; mysql -u root -e "'
start_replica_cmd+="$start_replica_stmt"
start_replica_cmd+='"'
docker exec mysql_replica sh -c "$start_replica_cmd"

docker exec mysql_replica sh -c "export MYSQL_PWD=111; mysql -u root -e 'SHOW REPLICA STATUS \G'"
