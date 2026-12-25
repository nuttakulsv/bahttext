#!/bin/sh
# Runs every vector through a real MySQL or MariaDB. Usage: test/mysql.sh mysql:8.4
set -eu
cd "$(dirname "$0")/.."
name=bahttext-test
docker run -d --rm --name $name -e MYSQL_ROOT_PASSWORD=test -e MYSQL_ROOT_HOST=% -e MYSQL_DATABASE=test "$1" --character-set-server=utf8mb4 >/dev/null
trap 'docker stop -t 1 $name >/dev/null' EXIT
client=$(docker exec $name sh -c 'command -v mysql || command -v mariadb')
sql() { docker exec -i $name "$client" -h127.0.0.1 -uroot -ptest --default-character-set=utf8mb4 -N test 2>/dev/null; }
n=0; until echo 'select 1' | sql >/dev/null; do n=$((n + 1)); [ $n -lt 60 ] || { docker logs $name; exit 1; }; sleep 1; done
docker exec -i $name "$client" -h127.0.0.1 -uroot -ptest --default-character-set=utf8mb4 test < sql/mysql.sql
awk -F'\t' '{ gsub(",", "", $1); print "select bahttext(" $1 ");" }' vectors.tsv | sql > got.txt
cut -f2 vectors.tsv | diff - got.txt && echo "ok $1: $(wc -l < got.txt) answers"
rm got.txt
