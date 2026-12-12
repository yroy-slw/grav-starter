# Grav starter

Base réutilisable pour les sites Grav 2. Ce dépôt est le dossier `user/` de Grav :
le cœur (`system/`, `vendor/`, `bin/`) n'est pas versionné, le script `tools/grav.sh` l'installe.

## Lancer le site en local

Prérequis : PHP 8.3 ou plus (`php -v` ; sur macOS : `brew install php`).

```bash
tools/grav.sh install   # une seule fois : installe Grav dans ../<nom-du-depot>-grav
tools/grav.sh serve     # à chaque fois : http://localhost:8000
```

1. Ouvrir http://localhost:8000/admin et créer le compte administrateur.
2. Le site est sur http://localhost:8000 (FR) et http://localhost:8000/en (EN).

Commandes Grav : `tools/grav.sh bin/grav clear` (vider le cache), `tools/grav.sh bin/gpm update`, etc.

## Créer un nouveau site

```bash
git clone <url-du-starter> mon-site && cd mon-site
git remote rename origin upstream
git remote add origin <url-du-depot-du-site>
tools/grav.sh install && tools/grav.sh serve
```

Récupérer une amélioration du starter : `git pull upstream main`.

## Vérifier

```bash
tools/check.sh                   # pages FR/EN, contact, 404, admin, erreurs dans logs/grav.log
```

Doit finir par « Tout est OK » avant chaque commit. Pages propres à un site : `tools/check-urls.txt`
(une ligne par page : `<chemin> <code attendu> [texte attendu]`).

## Mettre à jour Grav et les plugins

Jamais en production ni depuis l'admin d'un site client.

1. Dans le starter : `tools/grav.sh bin/gpm selfupgrade` puis `tools/grav.sh bin/gpm update`.
2. `tools/check.sh`, puis committer `plugins/` et `config/versions.yaml`.
3. Dans chaque site : `git pull upstream main`, `tools/check.sh`, déployer.

## CSS

SCSS (SMACSS) dans `themes/starter/scss/`, compilé dans `themes/starter/css/main.css` (commité).

```bash
cd themes/starter
nvm use && npm install   # une seule fois (Node ≥ 20.19)
npm run watch            # développement
npm run build            # avant de commiter
```

## Ce que contient le starter

- **Thème `starter`** : HTML accessible, couleurs et logo réglables (Admin > Thèmes), SEO (titre, description,
  Open Graph, canonical, hreflang), `/sitemap.xml`, JSON-LD sur l'accueil.
- **Modèles de page** : `default` (onglet SEO), `team` (liste de personnes), `cards` (liste de blocs).
- **Bilingue** : FR à la racine, EN sous `/en`. Une page = `nom.fr.md` + `nom.en.md`.
- **Options du site** et **Menus** : pages cachées éditables dans l'admin (coordonnées, réseaux, menus header/footer).
- **Comptes clients** : groupe « Éditeurs » (pages, médias, menus, options ; rien d'autre).
- **Redirections 301** : `config/site.yaml` → `redirects:`.
- **Plugins** : admin2 et ses dépendances uniquement.

Config de production dans `config/`, surcharges locales dans `env/localhost/config/`.
Détails techniques et règles pour les IA : `AGENTS.md`.
