#!/usr/bin/env bash
# Installation de Campus+ sur un serveur Ubuntu neuf (Oracle Cloud). À lancer avec : bash installer.sh
set -euo pipefail
DOSSIER="$HOME/campus-plus"
DEPOT="https://raw.githubusercontent.com/thomas-pns/campus-plus/main/deploy/oracle"

echo "1/4 Docker"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi

echo "2/4 Pare-feu du serveur (ports 80 et 443)"
# Les images Ubuntu d'Oracle bloquent tout sauf SSH dans iptables : on ouvre le web.
for port in 80 443; do
  sudo iptables -C INPUT -p tcp --dport "$port" -m state --state NEW -j ACCEPT 2>/dev/null \
    || sudo iptables -I INPUT 1 -p tcp --dport "$port" -m state --state NEW -j ACCEPT
done
if command -v netfilter-persistent >/dev/null; then sudo netfilter-persistent save; fi

echo "3/4 Fichiers de Campus+ dans $DOSSIER"
mkdir -p "$DOSSIER"
cd "$DOSSIER"
for f in docker-compose.yml Caddyfile .env.exemple; do curl -fsSL "$DEPOT/$f" -o "$f"; done
if [ ! -f .env ]; then
  read -rp "Adresse de Campus+ (ex. campusplus.duckdns.org) : " domaine
  echo "DOMAINE=$domaine" > .env
fi

echo "4/4 Démarrage"
sudo docker compose up -d
sudo docker compose ps
echo
echo "C'est lancé. Ouvre https://$(cut -d= -f2 .env) (le certificat peut prendre une minute)."
