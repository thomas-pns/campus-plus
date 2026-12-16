# Héberger Campus+ sur un serveur Oracle Cloud (gratuit)

Ce guide remplace le NAS par une machine virtuelle Oracle Cloud « Always Free ».
Tout tient dans le dossier [`deploy/oracle`](../deploy/oracle) :

- **Campus+**, l'image publiée par GitHub à chaque envoi sur `main` (x86 et ARM) ;
- **Caddy**, qui fournit le HTTPS et renouvelle seul le certificat Let's Encrypt ;
- **Watchtower** (fork `nickfedor/watchtower`, car l'image d'origine ne marche plus avec Docker 29), qui installe les nouvelles versions et supprime les anciennes images.

## 1. La machine virtuelle

- **Image : Ubuntu 24.04** (ou 22.04). Ubuntu 20.04 n'est plus suivi depuis avril 2025 : si la VM vient d'être créée, recrée-la plutôt.
- **Forme :** une instance Ampere (ARM, `VM.Standard.A1.Flex`) entre dans l'offre gratuite. L'image Campus+ est construite pour ARM comme pour x86.
- Garde la clé SSH que propose Oracle à la création.

## 2. Ouvrir le web dans Oracle (une seule fois)

Console Oracle > **Networking > Virtual cloud networks** > ton réseau > **Security Lists** > *Default Security List* > **Add Ingress Rules** :

| Source CIDR | Protocole | Port de destination |
|---|---|---|
| `0.0.0.0/0` | TCP | `80` |
| `0.0.0.0/0` | TCP | `443` |

Le port 80 sert à obtenir le certificat HTTPS ; le site lui-même passe en 443.

## 3. Un nom de domaine

Le HTTPS (obligatoire pour l'appli installée et les notifications) demande un nom. Sans domaine à toi, **DuckDNS** est gratuit :

1. Connecte-toi sur [duckdns.org](https://www.duckdns.org) (compte GitHub ou Google).
2. Crée un sous-domaine, par exemple `campusplus`.
3. Dans **current ip**, mets l'**IP publique** de la VM (console Oracle > ton instance), puis *update ip*.

L'IP publique d'une VM Oracle ne change pas tant que l'instance n'est pas supprimée : pas besoin de mise à jour automatique.

## 4. Installer

En SSH sur la VM :

```bash
curl -fsSLO https://raw.githubusercontent.com/thomas-pns/campus-plus/main/deploy/oracle/installer.sh
bash installer.sh
```

Le script installe Docker, ouvre les ports 80 et 443 dans le pare-feu de la VM (les images Ubuntu d'Oracle les bloquent), télécharge les fichiers dans `~/campus-plus`, demande l'adresse (par ex. `campusplus.duckdns.org`) et démarre tout.

Vérification : `https://campusplus.duckdns.org/api/sante` affiche `{"ok":true,"version":"…"}`. La version est le commit GitHub de l'image : quand elle correspond au dernier commit de `main`, la mise à jour est arrivée (elle s'affiche aussi en bas des Réglages).

## 5. Au quotidien

```bash
cd ~/campus-plus
sudo docker compose ps            # état des conteneurs
sudo docker compose logs -f campus-plus
sudo docker compose logs watchtower   # mises à jour appliquées
df -h /                           # place restante sur le disque
```

**Sauvegarde :** tout ce qui compte est dans `~/campus-plus/data` (données chiffrées et clé `cle-secrete`). Sans la clé, les données sont illisibles : garde une copie de ce dossier ailleurs.

## En venant du NAS

- Les données du NAS ne sont pas nécessaires : chaque élève se reconnecte et tout est resynchronisé depuis MyCPE et e-campus.
- L'adresse change : il faut réinstaller l'appli sur l'écran d'accueil depuis la nouvelle adresse et réactiver les notifications dans Réglages.
- Pour que l'ancienne adresse renvoie vers la nouvelle (et nettoie les applis installées), voir [`deploy/demenagement`](../deploy/demenagement/README.md).
