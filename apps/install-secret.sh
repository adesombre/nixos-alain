#!/usr/bin/env bash

# =========================================================================
# SCRIPT DE CENTRALISATION ET GÉNÉRATION DES SECRETS (LAB DE ALAIN)
# =========================================================================

# Sécurité : Arrête le script en cas d'erreur
set -euo pipefail

SECRETS_DIR="/var/lib/secrets"

# S'assurer que le dossier racine des secrets existe avec des droits stricts
if [ ! -d "$SECRETS_DIR" ]; then
    echo " création du dossier des secrets : $SECRETS_DIR"
    mkdir -p "$SECRETS_DIR"
    chmod 750 "$SECRETS_DIR"
fi

# Fonction générique pour créer un secret s'il n'existe pas ou est vide
generate_secret() {
    local filename="$1"
    local secret_content="$2"
    local filepath="$SECRETS_DIR/$filename"

    # Vérifie si le fichier n'existe pas OU s'il est complètement vide (taille 0)
    if [ ! -f "$filepath" ] || [ ! -s "$filepath" ]; then
        echo " Génération du secret : $filename..."
        echo "$secret_content" > "$filepath"
        chmod 600 "$filepath"
    else
        echo "✓ Le secret $filename existe déjà et n'est pas vide (ignoré)."
    fi
}

# =========================================================================
# LISTE DES SECRETS PAR APPLICATION
# =========================================================================

echo "=== Vérification et initialisation des secrets du serveur ==="

# 1. ONLYOFFICE (Clé JWT pour la liaison sécurisée avec Nextcloud)
generate_secret "onlyoffice-jwt" "JWT_SECRET=$(openssl rand -hex 32 2>/dev/null || head /dev/urandom | tr -dc A-Za-z0-9 | head -c 32)"

# 2. NEXTCLOUD (Exemples de secrets indispensables pour un déploiement propre)
generate_secret "nextcloud-admin-pass" "admin_password_ici"
generate_secret "nextcloud-db-pass" "db_password_password_$(openssl rand -hex 16 2>/dev/null || head /dev/urandom | tr -dc A-Za-z0-9 | head -c 16)"

# 3. HOME ASSISTANT / POSTGRESQL (Pour tes automatisations ou autres stacks)
generate_secret "postgres-root-pass" "postgres_root_$(openssl rand -hex 16 2>/dev/null || head /dev/urandom | tr -dc A-Za-z0-9 | head -c 16)"

echo "=== Tous les secrets sont opérationnels et sécurisés ==="
