#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for f in shell.qml phase0.qml modules/dashboard/Dashboard.qml modules/island/Island.qml README.md docs/ROADMAP.md; do
  test -s "$f" || { echo "Missing or empty: $f"; exit 1; }
done
echo 'Project structure OK. Running qmllint.'
lint=/usr/lib/qt6/bin/qmllint
[[ -x "$lint" ]] || lint=qmllint
"$lint" productivity-test.qml settings-test.qml fusion-test.qml launcher-test.qml controls.qml modules/core/*.qml modules/dashboard/Services.qml modules/launcher/*.qml dashboard.qml classic.qml modules/classic/Dashboard.qml modules/dashboard/{Player,Gauge,Weather,Preferences,PerfCard,DashboardOverview,WeatherForecast}.qml hover.qml modules/hover/Dashboard.qml modules/frame/*.qml modules/productivity/*.qml smoke.qml preview.qml modules/preview/Dashboard.qml shell.qml phase0.qml modules/{island/Island,dashboard/Dashboard}.qml
