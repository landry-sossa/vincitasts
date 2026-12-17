# Rapport de TP – CI/CD M1

Nom(s) : SOSSA  landry 
Dépôt : https://github.com/landry-sossa/vincitasts


## Jour 0 - verification du bon fonctionnnement de l'app
![Test Python](images/test.png)
## Jour 1 – Contrôle des changements et premier pipeline

### 1. Règles de protection de la branche `main`

Règles activées et justification :

- **Restriction des suppressions** : empêche la suppression accidentelle de la branche principale.
- **Blocage des pushs forcés** : conserve l'historique Git et évite l'effacement de commits.
- **Pull Request obligatoire** : impose une revue avant toute modification de `main`.
- **Approbation obligatoire** : garantit qu'un autre contributeur valide les changements.
- **Revue des Code Owners** : fait relire les fichiers sensibles par les personnes responsables.
- **Résolution des conversations obligatoire** : évite de fusionner une PR avec des remarques non traitées.
- **Checks CI obligatoires** : bloque la fusion lorsque les tests ou le lint échouent.
- **Branche à jour avant fusion** : garantit que la PR est testée avec la dernière version de `main`.
- **Liste de contournement vide** : applique les règles à tous les contributeurs.

**Preuve :**

![Règles de protection de la branche main](images/refus-push-direct.png)

### 2. Refus du push direct

**Preuve du refus :**

![Refus du push direct sur la branche main](images/protection-branche-main.png)

### 3. Pull Request et revue

**Preuve de la Pull Request, du commentaire de revue et de l'approbation :**

![Pull Request priorité](images/pull-request-priorite.png)

### 3.1 Pull resquest modification python
**Preuve de la modification**
![Preuve](images/preuve.png) 

**Vérification python**
![vérification](images/verif.png) 

### 4. Premier pipeline CI

**Preuve de l'exécution réussie du pipeline :**

![Exécution réussie du pipeline CI](images/pipeline-ci-succes.png)

**Durée totale du job :10s**  
**Durée de l'étape `pip install` : 3s**

### 5. Échec volontaire du test

**Preuve du test en échec et de la cause affichée dans les logs :**

![Échec volontaire du test](images/pipeline-ci-echec.png)

**Temps écoulé entre le push et la détection de l'échec :5s**  

**Pourquoi cette durée est-elle importante pour l'équipe ?**

Cette durée est importante parce qu’elle mesure la rapidité du retour d’information donné aux développeurs. Plus elle est courte, plus l’équipe peut détecter rapidement une régression, corriger le problème avant la fusion et limiter le temps passé à rechercher la cause de l’erreur. À l’inverse, un pipeline lent ralentit les revues, les livraisons et la résolution des incidents.

### 6. Pipeline industrialisé

**Preuve des jobs `Lint`, `Test (Python 3.11)` et `Test (Python 3.12)` :**

![Jobs lint et tests matriciels](images/pipeline-matrice.png)

**Preuve de l'artefact JUnit :**

![Artefact du rapport JUnit](images/artifact-junit.png)

### 7. Cache des dépendances

| Exécution | Durée de `pip install` 3.11|  Durée de `pip install` 3.12|
|---|---|---:|
| Sans cache |7s |4s | 
| Premier passage avec cache | | |
| Deuxième passage avec cache | | |

![Preuve sans cache 3.11](images/sans_cache.png)

![Preuve sans cache 3.12](images/sans_cache1.png)

**Analyse :**

### 8. Checks obligatoires et blocage de la fusion

**Preuve qu'une Pull Request avec un test en échec ne peut pas être fusionnée :**
![Blocage de la fusion avec un test en échec](images/image.png)
![Blocage de la fusion avec un test en échec](images/blocage-pr-echec.png)

### 9. Badge CI

**Preuve du badge affiché dans le README :**

![Badge CI](images/badge1.png)

### Difficultés rencontrées

## Jour 2 – Build, versionnement et déploiement continu

### 1. Conteneurisation de VinciTasks

L'application est fournie dans une image Docker multi-stage afin de séparer l'installation des dépendances Python de l'image finale. L'étape de build utilise `python:3.12-slim`, installe les dépendances dans `/install`, puis l'image finale reprend uniquement les dépendances nécessaires et le code applicatif.

Le conteneur respecte les configurations suivantes :

- image de base : `python:3.12-slim` ;
- utilisateur non root : UID `10001` ;
- base SQLite : `/tmp/vincitasks.db` ;
- serveur : Gunicorn sur le port `8000` ;
- commande de démarrage : `gunicorn -b 0.0.0.0:8000 wsgi:app` ;
- variable `APP_VERSION` configurable au build ;
- health check sur `http://127.0.0.1:8000/health`.

Le fichier `.dockerignore` exclut notamment `.git`, `.venv`, `tests`, `*.db`, les caches Python et la documentation.

### 2. Test du conteneur en local

Les commandes suivantes ont été utilisées pour construire, démarrer et tester l'image :

```bash
docker build --build-arg APP_VERSION=0.0.1-local -t vincitasks:local .
docker run -d --name vt -p 8000:8000 vincitasks:local
curl http://localhost:8000/health
docker exec vt id
docker rm -f vt
```



**Preuve du test local :**

![Test local du conteneur VinciTasks](images/jour2-test-local.png)

### 3. Comparaison entre image slim et image complète

L'image complète permet de vérifier l'impact du choix de base sur la taille finale.

```bash
docker build --build-arg APP_VERSION=0.0.1-local -t vincitasks:slim .
docker build --build-arg APP_VERSION=0.0.1-local -f Dockerfile.full -t vincitasks:full .
docker images vincitasks
```

**Preuve des tailles :**

![Comparaison des tailles Docker](images/jour2-tailles-images.png)

### 4. Build et publication dans le pipeline CD

Le workflow `.github/workflows/cd.yml` est déclenché pour :

- chaque fusion ou push sur `main` ;
- chaque tag correspondant au modèle `v*.*.*`.

Le job `image` réalise les opérations suivantes :

1. vérification du dépôt avec `actions/checkout` ;
2. activation de Docker Buildx ;
3. connexion à GHCR avec `GITHUB_TOKEN` ;
4. génération des tags SemVer et SHA ;
5. build et publication de l'image ;
6. activation du cache GitHub Actions ;
7. exposition de la version et du digest de l'image.

Le pipeline utilise uniquement les permissions nécessaires :

- lecture du contenu du dépôt ;
- écriture des paquets GHCR pour le job de build ;
- lecture des paquets GHCR pour les jobs de déploiement.
![Récap](images/recap.png)

**Première version publiée :**

**Digest de l'image `1.0.0` :**

```text
À relever depuis GHCR : sha256:babaadf72d4eda26eaca1f1cbfca2396aaea231a1de866c966d68c02324deddc
```

**Preuve de publication GHCR :**

![Package GHCR VinciTasks](images/jour2-ghcr.png)

### 5. Environnements recette et production

L'environnement `recette` ne nécessite aucune approbation et accepte les déploiements depuis `main` et les tags `v*.*.*`.

L'environnement `production` est protégé par une règle de revue obligatoire. L'approbation est réalisée par le binôme ou par un relecteur autorisé.

Le job `deploy-recette` déploie l'image par digest sur le runner GitHub puis exécute `smoke-test.sh`. Le job `deploy-production` est lancé uniquement après le succès de la recette, déploie la même image par digest et publie un résumé contenant l'image, la version, le commit et l'auteur.

**Capture de l'attente d'approbation :**

![Attente d'approbation production](images/jour2-attente-production.png)

**Capture du résumé de déploiement :**

![Résumé du déploiement production](images/jour2-resume-production.png)

### 6. Release `v1.1.0`

La release `v1.1.0` est créée automatiquement uniquement à partir d'un tag `v*.*.*`, après les déploiements en recette et en production.

Elle représente un incrément **mineur** SemVer : le champ `priority` ajoute une nouvelle fonctionnalité tout en conservant la compatibilité avec les données et les opérations existantes. Une nouvelle fonctionnalité compatible augmente le nombre mineur de `1.0.0` vers `1.1.0`, alors qu'un changement incompatible augmenterait le nombre majeur.

**Preuve de la release GitHub :**

![Release v1.1.0](images/jour2-release-v1.1.0.png)

![Release v1.1.0](images/jour2-release.png)
### 7. Retour arrière

Le workflow `.github/workflows/rollback.yml` peut être lancé manuellement avec une entrée obligatoire `version`. Il vérifie que l'image existe dans GHCR, la déploie dans l'environnement `production`, puis exécute un test de fumée avec la version demandée.

Exercice d'incident réalisé pour la version `1.1.0` déclarée défectueuse :

| Événement | Heure |
|---|---:|
| Décision de revenir à `1.0.0` | `16:17:37 CET` (`15:17:37 UTC`) |
| Test de fumée réussi | `16:19:12 CET` (`15:19:12 UTC`) |
| Temps de restauration | `1 min 35 s` |

![Evénement](images/ev.png)
**Mesure :** temps de restauration = heure du test de fumée réussi - heure de la décision.

**Capture du workflow de retour arrière :**

![Rollback vers 1.0.0](images/jour2-rollback.png)

Deux actions peuvent réduire ce temps :

1. réduire le délai d'attente d'approbation grâce à une astreinte ou un relecteur toujours disponible pour les retours arrière ;
2. pré-tirer les images connues comme stables et automatiser le rollback après l'échec persistant du test de fumée.


### Bonus
### Remplacer le tag manuel par release-please
![Preuve:](images/preuve2.png)


### création de docker compose et test
![Docker compose test:](images/compose.png)

### Rédaction du manifeste Kubernetes (Deployment + Service) 
voir : k8s/deployment.yaml

## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)

## Jour 4 – DAST, non-régression, performance du pipeline
