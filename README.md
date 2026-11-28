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

## Options du site (équivalent de la page d'options ACF, traduisible)

Page cachée `pages/options/options.<lang>.md` (non routable, hors menu), modèle `options` :
coordonnées, horaires, réseaux sociaux, texte du pied de page. Le thème l'expose à tous les templates
dans la langue active : `{{ options.contact.email }}`, `{% for link in options.social %}`.
Partials prêts à l'emploi : `partials/coordinates.html.twig`, `partials/social.html.twig`.
Page cachée **Menus** (`pages/menus/menus.<lang>.md`, modèle `menus`) : zones de menu composées à la main, par langue (`menus.main` = header, `menus.footer`),
chaque lien = une page choisie dans une liste ou une URL externe, sous-menus possibles pour le menu principal.
Menu principal vide = menu automatique. Afficher une zone : `{% include 'partials/menu.html.twig' with { zone: 'footer' } %}`.
La config du thème (Admin > Thèmes) ne garde que l'identité visuelle : couleurs et logo.

**Admin** : « Menus » et « Options du site » apparaissent au premier niveau de la barre latérale (déclarés dans `themes/starter/starter.php`, événement `onApiSidebarItems`).

## Agents IA

Consignes pour les IA (carte, règles, recettes) : `AGENTS.md` (lu aussi via `CLAUDE.md`). Règles propres à un site : `SITE.md` dans le dépôt du site.

## Comptes clients

Groupe **Éditeurs** (`config/groups.yaml`) : pages, médias, Menus et Options du site uniquement.
Ni configuration, ni plugins/thèmes, ni mises à jour, ni comptes. Créer le compte client dans
Admin > Utilisateurs et lui donner ce groupe (sans cocher « super utilisateur »).

## Redirections et SEO technique

- Redirections 301 des anciennes URL dans `config/site.yaml` (`redirects:`), exemples en commentaire.
  Anglais : source avec `/en`, cible sans `/en`.
- `/sitemap.xml` multilingue (hreflang) généré par le thème, sans plugin. Exclut les pages « Masquer aux moteurs ».
  À déclarer dans Google Search Console (et ajouter `Sitemap: https://domaine/sitemap.xml` au robots.txt du serveur).
- Données structurées JSON-LD (schema.org) sur l'accueil, depuis Options du site (type, adresse, téléphone, réseaux).
- Image de partage par défaut : Admin > Thèmes > Starter.

## CSS : SCSS organisé en SMACSS

Sources dans `themes/starter/scss/`, compilées par Dart Sass vers `themes/starter/css/main.css` (fichier commité : le serveur n'a pas besoin de Node).

- `settings/` variables et mixins Sass (`@include mq(md)`) ; `base/` éléments HTML ;
  `layout/` zones de page, préfixe `.l-` ; `module/` composants ; `state/` préfixes `.is-` / `.has-` ;
  `theme/` variables CSS (`:root`), dont les couleurs que l'admin peut remplacer.
- La classe du `body` est `tpl-<template>` pour ne pas entrer en conflit avec les modules.

```bash
cd user/themes/starter
nvm use            # Node 24 (.nvmrc), Sass demande Node >= 20.19
npm install        # une seule fois
npm run watch      # pendant le développement
npm run build      # avant de commiter (CSS compressé)
```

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

Règle : jamais directement en production ni depuis l'admin d'un site client.

1. Dans le starter en local : `bin/gpm selfupgrade` puis `bin/gpm update`.
2. Vérifier : `user/tools/check.sh http://localhost:8001` (pages FR/EN, contact, 404, admin,
   erreurs PHP/Twig et nouvelles erreurs dans `logs/grav.log`). Code de sortie 0 = OK.
   Pour un site, lister ses propres pages dans `user/tools/check-urls.txt`
   (une ligne par page : `<chemin> <code attendu> [texte attendu]`).
3. Committer, puis dans chaque site : `git pull upstream main`, relancer `check.sh`, déployer.


En local : `bin/gpm selfupgrade` puis `bin/gpm update`, tester, puis committer `user/plugins` et `user/config/versions.yaml`.
Sur le serveur, `git pull` dans `user/` + mise à jour du cœur avec `bin/gpm selfupgrade`.
