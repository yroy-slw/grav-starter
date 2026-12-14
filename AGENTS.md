# AGENTS.md — Grav starter

Instructions pour les agents IA (Claude, Codex, Cursor, Copilot…) qui travaillent sur ce dépôt.
Lire aussi `SITE.md` s'il existe : règles propres au site (charte, pages, contenus). Il n'existe pas dans le starter.

## Contexte

- Ce dépôt est le dossier `user/` d'une installation **Grav 2** (CMS fichiers plats, PHP ≥ 8.3) avec l'admin **admin2**.
  Le cœur (`../system/`, `../vendor/`, `../bin/`) n'est pas versionné et est écrasé à chaque mise à jour.
- Deux sortes de dépôts : le **starter** (public, générique) et **un dépôt par site** cloné depuis le starter
  (remote `upstream` = starter, `origin` = site). Les améliorations génériques se font dans le starter,
  puis chaque site fait `git pull upstream main`.
- Sites bilingues : **FR à la racine `/`, EN sous `/en`**. Une page = `nom.fr.md` + `nom.en.md` ;
  le slug anglais se règle avec `slug:` dans l'en-tête.
- Hébergement cible : Infomaniak (Apache), déploiement par `git pull`.

## Règles impératives

1. **Ne jamais modifier** `../system/`, `../vendor/` ni le code des plugins dans `plugins/`.
   Pour changer un template du cœur ou d'un plugin, le copier dans `themes/starter/templates/` (le thème passe devant).
2. **Starter public** : rien de propre à un client (textes, logos, coordonnées, couleurs de marque) et **aucun secret**.
   Identifiants SMTP, clés : uniquement dans `env/<domaine>/config/…` (ignoré par Git). Ne jamais committer
   `accounts/`, `data/`, `*-private.php`, `config/security.yaml`.
3. **Pas d'éditeur de contenu libre** dans les modèles sur mesure : on retire `content` (`unset@: true`)
   et on déclare des champs `header.*`. Seul le modèle `default` garde l'éditeur Markdown.
4. **Pas de nouveau plugin** sans accord explicite (sécurité : surface minimale). Préférer Twig + blueprints.
5. **Pas de mise à jour de Grav ou des plugins** directement sur un site : d'abord dans le starter
   (`bin/gpm selfupgrade`, `bin/gpm update`), vérification, commit, puis `git pull upstream main` dans les sites.
6. **Avant chaque commit** : `tools/check.sh [url]` doit finir par « Tout est OK » (code 0).
   Si le CSS a changé : `npm run build` dans `themes/starter/` et committer `css/main.css`.
7. Twig : toujours échapper par défaut ; `|raw` seulement pour du HTML produit par Grav (`page.content`, `|markdown`).
   Pas de Twig dans le contenu des pages (`process_twig: false`).

## Carte du dépôt

| Quoi | Où |
|---|---|
| Config prod / surcharges locales | `config/` / `env/localhost/config/` |
| Redirections 301 | `config/site.yaml` → `redirects:` (EN : source **avec** `/en`, cible **sans** `/en`) |
| Groupes (comptes clients « Éditeurs ») | `config/groups.yaml` |
| Pages | `pages/NN.slug/<modele>.<lang>.md` (le nom du fichier = le modèle) |
| Options du site (coordonnées, horaires, réseaux, pied de page) | page cachée `pages/options/options.<lang>.md` |
| Menus par zone (`main` = header, `footer`) | page cachée `pages/menus/menus.<lang>.md` |
| Sitemap | `pages/sitemap/sitemap.md` + `templates/sitemap.xml.twig` |
| Templates | `themes/starter/templates/` (squelette commun : `partials/base.html.twig`) |
| Formulaires de l'admin (blueprints) | `themes/starter/blueprints/<modele>.yaml` |
| Variables Twig globales (`options`), entrées de la barre latérale admin | `themes/starter/starter.php` |
| Config du thème (couleurs, logo, image de partage) | `themes/starter/blueprints.yaml` + `starter.yaml` |
| Traductions de l'interface | `themes/starter/languages.yaml` (clés `THEME_STARTER.*`) |
| SCSS (SMACSS) | `themes/starter/scss/` → compilé dans `css/main.css` |
| Vérification après mise à jour | `tools/check.sh` (+ `tools/check-urls.txt` facultatif par site) |

## Données disponibles dans les templates

- `page.header.<champ>` : champs de la page courante (déclarés `header.<champ>` dans le blueprint).
- `options.contact.{company,type,street,postal_code,city,country,phone,email,map_url,hours}`,
  `options.social[]` (`label`, `url`), `options.footer_text`, `options.menus.{main,footer}` —
  dans la langue active (injectés par `starter.php`).
- `theme_var('colors.*')`, `theme_var('logo')`, `theme_var('share_image')` : identité visuelle (commune aux langues).
- Autre page : `grav.pages.find('/route')` (renvoie la traduction de la langue active).

## Recettes

### Nouveau modèle de page
1. `themes/starter/templates/<modele>.html.twig` : `{% extends 'partials/base.html.twig' %}` et redéfinir `{% block content %}`.
2. `themes/starter/blueprints/<modele>.yaml` :
   ```yaml
   title: Nom lisible
   extends@: default            # garde les onglets Options, SEO, Avancé
   form:
     fields:
       tabs:
         fields:
           content:
             fields:
               content:
                 unset@: true       # retire l'éditeur libre
               header.intro:
                 type: textarea
                 style: vertical    # libellé au-dessus, pleine largeur
                 label: Introduction
                 ordering@: header.title
   ```
3. Champ répétable : `type: list` avec sous-champs `.nom`. Lien vers une page : `type: pages` (+ `show_root: false`),
   rendu avec `grav.pages.find(item.page).url`.
4. Ajouter une page de démo FR/EN et une ligne dans `tools/check.sh` (DEFAULT_URLS) si le modèle est générique.

### Nouveau champ d'options ou nouvelle zone de menu
- Options : champ `header.<nom>` dans `blueprints/options.yaml`, valeur FR/EN dans `pages/options/options.<lang>.md`,
  lecture `options.<nom>`.
- Zone de menu : bloc `header.menus.<zone>` dans `blueprints/menus.yaml` (copier `footer`), puis
  `{% include 'partials/menu.html.twig' with { zone: '<zone>', class: 'grav-…', label: '…' } %}`.
  `class` = bloc BEM : le menu génère `<bloc>__list`, `__item`, `__link`, `__sublist` (+ état `.is-active`).

### Formulaire
Défini dans l'en-tête de la page (`form:`), libellés = clés de traduction, `id:` sur chaque champ (labels liés),
anti-spam `honeypot` + `cap`, process : `captcha`, `save`, `email`, `message`, `reset`. Voir `pages/04.contact/`.

### CSS (SMACSS)
- **Espace de noms `grav-`** sur toutes les classes du thème (`$grav` dans `settings/_variables.scss`,
  écrit `.#{$grav}-team` en SCSS et `grav-team` en dur dans les gabarits). Pas sur les états `is-` / `has-`.
- `settings/` variables et mixins (`@include mq(md)`), `base/` éléments nus, `layout/` préfixe `.grav-l-`,
  `module/` composants (BEM : `.grav-team`, `.grav-team__name`), `state/` préfixes `.is-` / `.has-`,
  `theme/` variables CSS `:root`.
- BEM strict : un module ne cible que ses classes `bloc__element--modificateur` (pas d'id, pas de `.bloc a`).
  Seule exception : un état SMACSS sur un élément (`.grav-nav__item.is-active > .grav-nav__link`).
- Un fichier = un bloc, écrit une seule fois (`.#{$grav}-nav { … }`) ; éléments et modificateurs imbriqués
  avec `&` : `&__list`, `&__item`, `&--active`, `&:hover`. Indentation 2 espaces.
- Classe du body : `grav-tpl-<modele>` (ne jamais réutiliser un nom de module comme nom de modèle sans ce préfixe).
- Node ≥ 20.19 (`nvm use` lit `.nvmrc`) ; `npm run watch` / `npm run build` dans `themes/starter/`.

### Indentation
`.editorconfig` fait foi : 2 espaces (SCSS, YAML, JS, shell), 4 espaces (Twig, HTML, PHP), LF, UTF-8.
VS Code : installer les extensions recommandées (`.vscode/extensions.json`).

## Commandes utiles (depuis la racine du dépôt)

```bash
tools/grav.sh install                     # installer le cœur de Grav dans ../<dépôt>-grav (une fois)
tools/grav.sh serve                       # serveur local http://localhost:8000
tools/grav.sh bin/grav clear              # vider le cache après modification de config/blueprints
tools/check.sh                            # vérification
tools/grav.sh bin/plugin login new-user   # créer un compte (local)
```

## Accessibilité et SEO (à préserver)

- Un seul `h1` par page, `lang` sur `<html>`, lien d'évitement, `aria-current` sur l'élément de menu actif,
  `label` lié à chaque champ de formulaire.
- `partials/seo.html.twig` gère titre, description, canonical, hreflang, Open Graph ; JSON-LD sur l'accueil.
  Toute nouvelle page publique doit rester compatible (champ SEO « Masquer aux moteurs » respecté par le sitemap).
