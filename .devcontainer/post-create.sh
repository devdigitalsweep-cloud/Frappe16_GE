#!/bin/bash
set -e

echo "=== Setting up Frappe Bench ==="
cd /workspaces/Frappe16_GE

# Install node modules for oil_distribution frontend
echo "Installing frontend dependencies..."
cd apps/oil_distribution/frontend
npm install
cd /workspaces/Frappe16_GE

# Install Python requirements
echo "Installing Python requirements..."
pip install -e apps/frappe
pip install -e apps/erpnext
pip install -e apps/hrms
pip install -e apps/india_compliance
pip install -e apps/oil_distribution
bench setup requirements

# Build frontend
echo "Building frontend..."
bench build

# Restore site from backup
echo "Restoring site from backup..."
LATEST_DB=$(ls -t site_backup/*-database.sql.gz 2>/dev/null | head -1)
LATEST_FILES=$(ls -t site_backup/*-files.tar 2>/dev/null | head -1)
LATEST_PRIVATE=$(ls -t site_backup/*-private-files.tar 2>/dev/null | head -1)
LATEST_CONFIG=$(ls -t site_backup/*-site_config_backup.json 2>/dev/null | head -1)

if [ -n "$LATEST_DB" ]; then
  echo "Found backup: $LATEST_DB"
  bench --site dev.localhost restore --with-public-files "$LATEST_FILES" --with-private-files "$LATEST_PRIVATE" "$LATEST_DB" || true
fi

# Start bench
echo "=== Setup complete ==="
