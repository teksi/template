#!/usr/bin/env bash

set -e

INSTALL_DEPS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --install-deps|-i)
      INSTALL_DEPS=1
      shift
      ;;
    *)
      shift
      ;;
  esac
done

source .venv/bin/activate

if [[ $INSTALL_DEPS -eq 1 ]]; then
  .venv/bin/python -m pip install --ignore-installed ~/dev/pum
  #.venv/bin/python -m pip install --ignore-installed ~/dev/pirogue
  pyenv rehash
fi

export PGSERVICE=pg_temp

#psql "service=${PGSERVICE}" -v ON_ERROR_STOP=1 -f datamodel/roles/roles_drop.sql

psql -c "DROP DATABASE IF EXISTS temp;" "service=pg_temp dbname=postgres"
psql -c "CREATE DATABASE temp;" "service=pg_temp dbname=postgres"


psql -c "DROP SCHEMA IF EXISTS temp_od CASCADE;\
DROP SCHEMA IF EXISTS temp_sys CASCADE;\
DROP SCHEMA IF EXISTS temp_vl CASCADE;\
DROP SCHEMA IF EXISTS temp_cfg CASCADE;\
DROP SCHEMA IF EXISTS temp_app CASCADE;\
DROP ROLE IF EXISTS temp_viewer;\
DROP ROLE IF EXISTS temp_user;\
DROP ROLE IF EXISTS temp_manager;\
DROP ROLE IF EXISTS temp_sysadmin;"


#psql "service=${PGSERVICE}" -v ON_ERROR_STOP=1 -f datamodel/roles/roles_create.sql
#psql "service=${PGSERVICE}" -v ON_ERROR_STOP=1 -f datamodel/roles/roles_grant.sql

pum -v -p pg_temp -d datamodel install -p SRID 2056 --demo-data Aletsch

psql -c "DROP SCHEMA IF EXISTS temp_od CASCADE;\
DROP SCHEMA IF EXISTS temp_sys CASCADE;\
DROP SCHEMA IF EXISTS temp_vl CASCADE;\
DROP SCHEMA IF EXISTS temp_cfg CASCADE;\
DROP SCHEMA IF EXISTS temp_app CASCADE;\

pum -v -p pg_temp -d datamodel install -p SRID 2056 --demo-data Aletsch
