# Rediriger l'ancienne adresse de Campus+ vers la nouvelle

À utiliser sur l'**ancien** serveur (ici le NAS Synology) quand Campus+ a changé d'adresse.

Pourquoi pas une simple redirection ou un proxy vers le nouveau serveur ?
L'appli installée sur un téléphone garde en mémoire l'ancienne version (son *service worker*) : une redirection
ne la remplace pas et elle continue d'afficher d'anciennes données. Ce petit serveur :

- affiche « Campus+ a déménagé » avec la nouvelle adresse et les étapes pour réinstaller l'appli ;
- dans un simple onglet de navigateur, envoie directement vers la nouvelle adresse ;
- remplace le service worker de l'appli installée par un autre qui vide ses caches et se désinstalle ;
- répond « 410, a déménagé » aux appels `/api/…` de l'ancienne appli.

## Sur le NAS Synology

1. **Arrêter l'ancien Campus+** : Container Manager > Conteneur > `campus-plus` > Arrêter.
   (Il contient encore les identifiants chiffrés des élèves : une fois tout le monde passé, supprime-le avec son dossier de données.)
2. **Créer le dossier** `docker/campus-plus-demenagement` (File Station) et y mettre les fichiers de ce dossier :
   `docker-compose.yml`, `Caddyfile` et le dossier `site/` (`index.html`, `sw.js`).
3. Dans `docker-compose.yml`, vérifier `NOUVELLE_ADRESSE`.
4. **Container Manager > Projet > Créer** : chemin = ce dossier, source = le `docker-compose.yml` existant, puis *Terminé*.
5. **Panneau de configuration > Portail de connexion > Avancé > Proxy inversé** : une **seule** règle pour l'ancienne adresse
   (supprime les doublons, par exemple l'ancienne règle de Campus+ si tu en as créé une nouvelle) :

   | | Protocole | Nom d'hôte | Port |
   |---|---|---|---|
   | Source | HTTPS | `campus.<ton-nom>.synology.me` | 443 |
   | Destination | **HTTP** | `localhost` | **8790** |

6. **Sécurité > Certificat > Paramètres** : l'ancienne adresse doit toujours avoir son certificat.

Test : ouvre l'ancienne adresse dans un navigateur, tu dois arriver sur la nouvelle. Dans l'appli installée,
l'avis de déménagement s'affiche à la prochaine ouverture (parfois la deuxième, le temps que l'ancien service worker soit remplacé).

Garde ce petit serveur quelques mois, le temps que tout le monde ait réinstallé l'appli.
