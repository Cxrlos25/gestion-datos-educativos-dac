#!/bin/bash
set -e

OWNER="Cxrlos25"
REPO="gestion-datos-educativos-dac"
URL="https://github.com/$OWNER/$REPO.git"

echo "=== PROYECTO DAC: PUBLICACION ==="

# 1. Validar proyecto
python3 scripts/validate_dataset.py

# 2. Comprobar resultados
python3 -c '
import json,sys
r=json.load(open("evidence/validation_report.json"))
print("Aprobadas:",r["passed"])
print("Fallidas:",r["failed"])
print("Pendientes:",r["not_run"])
sys.exit(1 if r["failed"] else 0)
'

# 3. Revisar archivos sensibles
if find . -type f \( -name ".env" -o -name "*.pem" -o -name "*.p12" \) -not -path "./.git/*" | grep -q .; then
 echo "ERROR: Se encontraron archivos sensibles."
 exit 1
fi

# 4. Preparar Git
git init
git branch -M main

if [ -z "$(git config user.name || true)" ]; then
 git config user.name "Carlos Andre Hinostroza Altamirano"
fi

if [ -z "$(git config user.email || true)" ]; then
 echo "Configura tu correo de Git antes de continuar."
 exit 1
fi

git add -A

if ! git diff --cached --quiet; then
 git commit -m "Publicacion inicial del proyecto DAC"
fi

# 5. Crear repositorio si GitHub CLI está autenticado
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
 if ! gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  gh repo create "$OWNER/$REPO" --public
 fi
fi

# 6. Configurar destino
if ! git remote get-url origin >/dev/null 2>&1; then
 git remote add origin "$URL"
fi

REMOTE=$(git remote get-url origin)

if [[ "$REMOTE" != *"$OWNER/$REPO"* ]]; then
 echo "ERROR: El repositorio remoto no coincide."
 exit 1
fi

# 7. Comprobar acceso
if ! git ls-remote origin >/dev/null 2>&1; then
 echo "No se pudo acceder al repositorio."
 echo "Comprueba que exista y que tengas acceso."
 exit 1
fi

git fetch origin

if git show-ref --verify --quiet refs/remotes/origin/main; then
 if ! git merge-base --is-ancestor origin/main HEAD; then
  echo "ERROR: El repositorio remoto tiene cambios que deben revisarse."
  exit 1
 fi
fi

# 8. Publicar
git push -u origin main

echo "PUBLICACION FINALIZADA"
echo "https://github.com/$OWNER/$REPO"
