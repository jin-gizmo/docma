SHELL:=/bin/bash

repo_base=..

.PHONY: help init start stop unit up down coverage

include $(repo_base)/etc/make/help.mk

# ------------------------------------------------------------------------------
#+ **STOP!**
#+
#+ You should be doing this from the base directory rather than here.

#- Help brought to you by **MakeHelp** - https://github.com/jin-gizmo/makehelp.
# ------------------------------------------------------------------------------

## Initialise test environment
init:	duckdb

duckdb: services/duckdb/test.db

up:	start

down:	stop

## Start the docker containers providing test resources.
start:	duckdb
	docker compose up --renew-anon-volumes -d

## Stop the docker containers providing test resources.
stop:
	docker compose down --volumes

## Run the unit tests.
test:
	pytest -v -s

## Run the unit tests and produce a coverage report.
coverage:
	pytest --cov="$(repo_base)" --cov-report "html:$(repo_base)/dist/test/htmlcov"


## Remove ephemeral junk (orphan docker volumes etc).
clean:
	docker system prune -f
	docker volume prune -f
	docker network prune -f

services/duckdb/test.db:
	cat services/duckdb/init.d/*.sql | duckdb $@
