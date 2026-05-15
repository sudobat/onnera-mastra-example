#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> Comprobando que Wiki.js completó el setup..."
PAGE_COUNT="$(docker compose exec -T db psql -U wikijs -d wiki -tAc "SELECT COUNT(*) FROM users WHERE email != 'guest@example.com';")"
if [[ "${PAGE_COUNT}" -lt 1 ]]; then
  echo "ERROR: Ejecuta primero el setup en http://localhost:3000 o:"
  echo "  curl -X POST http://localhost:3000/finalize -H 'Content-Type: application/json' \\"
  echo "    -d '{\"adminEmail\":\"admin@onnera.local\",\"adminPassword\":\"OnneraDemo2026!\",\"adminPasswordConfirm\":\"OnneraDemo2026!\",\"siteUrl\":\"http://localhost:3000\",\"telemetry\":false}'"
  exit 1
fi

echo "==> Insertando datos de prueba (SQL)..."
docker compose exec -T db psql -U wikijs -d wiki -f - < docker/postgres/seed-wikijs-demo.sql

echo "==> Renderizando páginas y reconstruyendo árbol..."
docker compose cp docker/wikijs/post-seed.cjs wiki:/wiki/data/post-seed.cjs
docker compose exec -T wiki node /wiki/data/post-seed.cjs

echo ""
echo "Listo. Wiki: http://localhost:3000"
echo "Usuarios demo (contraseña: OnneraDemo2026!):"
echo "  - admin@onnera.local"
echo "  - laura.chen@onnera.local, marco.rios@onnera.local"
echo "  - elena.vazquez@onnera.local, pablo.nunez@onnera.local"
