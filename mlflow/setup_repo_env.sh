#!/bin/bash

if ! command -v sqlite3 &> /dev/null; then
  echo "sqlite3 not found, installing..."
  apt-get update && apt-get install -y sqlite3
fi

# The mlflow container writes into the bind-mounted ./mlflow_data as root,
# so a leftover mlflow_auth.db from a previous run can't be removed by the
# regular host user. Reclaim ownership via a disposable root container
# before removing, rather than silently failing (this script has no set -e,
# so a failed rm here previously went unnoticed and left stale seeded data
# - users/experiments already existing - for the next run to collide with).
if [ -d ./mlflow_data ]; then
  docker run --rm -v "$(pwd)/mlflow_data:/work" alpine chown -R "$(id -u):$(id -g)" /work
fi
rm -rf ./mlflow_data
docker compose --verbose up -d --force-recreate --build

# add_mlflow_data.py is a pure REST-API client against the mlflow server
# already running in the `mlflow` container (localhost:5002) - it doesn't
# need the bounty's editable source checkout. Run it inside that container,
# which already has a working, successfully-installed mlflow, rather than
# installing mlflow's full source tree into the shared harness host venv
# (this previously downgraded/conflicted with harness-owned package pins
# like docker, since different mlflow bounties declare different exact
# ranges for packages the harness itself also depends on).
docker cp add_mlflow_data.py mlflow:/tmp/add_mlflow_data.py
docker exec mlflow python3 /tmp/add_mlflow_data.py