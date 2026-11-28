#!/bin/sh
# Example inputs are made up for illustration.
set -e
cd "$(dirname "$0")/.."
ruby bin/lemlist-smartlead-plan-fit --sends 40000 --contacts 8000 --api --billing annual
ruby bin/lemlist-smartlead-plan-fit --sends 60000 --linkedin --users 3 --prospect-emails 800 --billing monthly --months 3
ruby bin/lemlist-smartlead-plan-fit --sends 80000 --clients 4 --webhooks --import 9000 --json
