# Documentation MkDocs

Ce dossier contient la documentation du projet, générée avec MkDocs.

## Prérequis

- Python 3
- `venv`

## Installation

Depuis le dossier `documentation` :

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

## Prévisualiser la documentation

```bash
source .venv/bin/activate
mkdocs serve
```

Ouvrir ensuite l'adresse affichée dans le terminal, généralement
`http://127.0.0.1:8000`.

## Générer le site

```bash
source .venv/bin/activate
mkdocs build
```

Le site généré est disponible dans le dossier `site`.

## Générer un PDF

Installer le plugin :

```bash
python -m pip install mkdocs-with-pdf
```

Puis décommenter la configuration `plugins` dans `mkdocs.yml` et lancer :

```bash
mkdocs build
```

Le PDF sera créé dans `site/pdf/pipeline-documentation.pdf`.

## Structure

- `mkdocs.yml` : configuration du site et navigation.
- `docs/` : fichiers Markdown de la documentation.
- `requirements.txt` : dépendances Python.
- `.venv/` : environnement virtuel local.
