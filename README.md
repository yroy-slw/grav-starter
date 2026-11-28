# Grav starter

Base réutilisable pour les sites Grav : c'est le dossier `user/` d'une installation Grav.
Le cœur de Grav (system/, vendor/, bin/…) n'est jamais versionné.

## Contenu

- **Thème `starter`** : HTML minimal et accessible, couleurs et logo réglables dans l'admin,
  sélecteur de langue sans plugin, balises SEO (titre, description, Open Graph, canonical, hreflang).
- **Blueprints de page** (`themes/starter/blueprints/`) :
  - `default` : ajoute un onglet **SEO** à toutes les pages (titre SEO, meta description, image de partage, noindex) ;
  - `team` : liste répétable de personnes (équivalent d'un repeater ACF) ;
  - `cards` : liste répétable de blocs titre, texte, lien (domaines, services…).
- **Multilingue FR/EN** : FR à la racine (`/`), EN sous `/en`. Une page = `nom.fr.md` + `nom.en.md`,
  le slug anglais se règle avec `slug:` dans l'en-tête.
- **Plugins** : uniquement admin2 et ses dépendances (api, login, form, email, flex-objects,
  shortcode-core, error, problems).
- **Sécurité** : erreurs masquées en production, cookies `secure`/`httponly`, CSP sur l'admin,
  2FA disponible, limitation des tentatives de connexion, pas d'inscription publique,
  clés API désactivées, pas de Twig dans le contenu.

## Environnements

`config/` contient la config de **production**. Les surcharges par machine vont dans
`env/<nom-de-domaine>/config/` (Grav les choisit selon le nom d'hôte) :

- `env/localhost/` : développement local (debug, pas de cache Twig, cookies sans HTTPS) ;
- `env/www.mon-domaine.ch/` : à créer pour le serveur (Infomaniak), si besoin.

## Lancer en local

```bash
cd ~/Desktop/GIT/grav/<site>
php -S localhost:8000 system/router.php
```

Puis ouvrir http://localhost:8000/admin. Au premier lancement, Grav demande de créer le compte administrateur.

## Créer un nouveau site à partir du starter

```bash
# 1. Installer Grav + admin (zip officiel) dans ~/Desktop/GIT/grav/<site>
# 2. Remplacer son dossier user/ par un clone du starter
cd ~/Desktop/GIT/grav/<site>
rm -rf user
git clone <url-du-starter> user
cd user
git remote rename origin upstream     # le starter reste accessible pour récupérer ses évolutions
git remote add origin <url-du-depot-du-site>
```

Récupérer plus tard une amélioration du starter : `git pull upstream main`.

## Mettre à jour Grav et les plugins

En local : `bin/gpm selfupgrade` puis `bin/gpm update`, tester, puis committer `user/plugins` et `user/config/versions.yaml`.
Sur le serveur, `git pull` dans `user/` + mise à jour du cœur avec `bin/gpm selfupgrade`.
