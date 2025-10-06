list:
    just --list
    

# list running containers
status:
    docker compose ps

# print and follow the logs for the containers
logs:
    docker compose logs -f

# run check.sh to check for running sql server and list databases
check:
    docker compose run -T --rm sqlcmd sh /var/opt/sqlcmd/scripts/check.sh < /dev/null

# Start the SQL Server containers in the background
up:
    docker compose up -d

# Stop and remove the containers.
down:
    docker compose down

# Rebuild the containers, removing volumes and running the import script. Complete rebuild.
rebuild:
    docker compose down -v
    sleep 2
    docker compose up -d
    sleep 10
    docker compose run -T --rm sqlcmd sh /var/opt/sqlcmd/scripts/importinspect.sh < /dev/null
    sleep 2
    just runsqlfiles
    sleep 2
    just check
    echo done


inspect:
    docker compose run --rm sqlcmd sh /var/opt/sqlcmd/scripts/inspect.sh < /dev/null

# run the sql files listed in the sqlcmd/scripts/sql/DBName directory
runsqlfiles dbname="_all_":
    echo "Running SQL files for {{dbname}}"
    docker compose run -T --rm sqlcmd sh /var/opt/sqlcmd/scripts/runsqlfiles.sh {{dbname}} < /dev/null

# drop into a sqlcmd shell for the specified database
sqlcmd dbname:
    docker compose run --rm -it sqlcmd /opt/mssql-tools/bin/sqlcmd -d {{dbname}}

# check if a stored procedure exists in the specified database
checkproc dbname procname:
    docker compose run --rm sqlcmd sh /var/opt/sqlcmd/scripts/checkproc.sh {{dbname}} {{procname}} < /dev/null

checkdates:
    docker compose run --rm -it sqlcmd /opt/mssql-tools/bin/sqlcmd -d Members -Q "SELECT COUNT(*) as TotalRecords, MIN(Date_Approved) as EarliestDate, MAX(Date_Approved) as LatestDate, MAX([Last Update]) as LastUpdate FROM NSSAR WHERE Date_Approved IS NOT NULL"