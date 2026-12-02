#!/usr/bin/env bash
# Render Build command for the admin. Render's custom build command replaces its default
# `bundle install`, so this runs it explicitly, then precompiles assets and migrates. Keep
# in sync with DEPLOY.md.
set -o errexit

bundle install

# Assets compile without a real secret; the dummy lets the production env boot for the task.
SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile
bin/rails assets:clean

# Migrations run here (not a preDeployCommand) because the service is on Render's free web
# plan, which doesn't run a preDeployCommand; Render's Rails guide recommends db:migrate in
# the build command for non-paid plans (https://render.com/docs/deploy-rails-8). DATABASE_URL
# is available at build time, and db:migrate triggers the db:privileges hook that grants
# reader_prod its read surface (see apps/admin/DEPLOY.md). reader_prod must already exist.
bin/rails db:migrate
