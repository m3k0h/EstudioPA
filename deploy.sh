#!/usr/bin/env bash
# Uso: ./deploy.sh "descripcion del cambio"
# Sube los cambios y crea un tag de versión automática.

set -e

MSG=${1:-"actualización demo"}
VERSION="v$(date +%Y.%m.%d)-$(date +%H%M)"

git add -A
git commit -m "$VERSION: $MSG"
git tag "$VERSION"
git push origin main
git push origin "$VERSION"

echo ""
echo "✓ Subido como $VERSION"
echo "  https://m3k0h.github.io/EstudioPA/estudioperezarias_homepage.html"
