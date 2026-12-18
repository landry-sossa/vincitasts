# Rapport de TP CI/CD M1

Nom(s) : SOSSA  landry 
Dépôt : https://github.com/landry-sossa/vincitasts


## Jour 0 - verification du bon fonctionnnement de l'app
![Test Python](images/test.png)
## Jour 1 Contrôle des changements et premier pipeline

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
| Premier passage avec cache |4s | 4s|
| Deuxième passage avec cache | 4s| 4s|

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

## Jour 2 Build, versionnement et déploiement continu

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

**Correction découverte après le merge sur `main` :**

Le workflow CD a révélé une erreur qui n'était pas visible dans les tests ni dans le pipeline Security : Gunicorn démarrait, puis échouait lors de l'initialisation SQLite avec `KeyError: 'DATABASE'`. Le module `app/db.py` demandait `current_app.config["DATABASE"]`, alors que `app/config.py` exposait uniquement `DB_PATH`. J'ai ajouté l'attribut `DATABASE = DB_PATH` dans la configuration. La validation locale a confirmé `13 passed`, puis le démarrage de l'image corrigée a répondu en `HTTP 200` sur `/health` avec `{"status":"ok","version":"diagnostic"}`.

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

## Jour 3 Sécurité dans le pipeline (secrets, SAST, SCA)

### Étape 1 : Inventaire des secrets

| Fichier et ligne | Règle gitleaks | Vrai secret ou faux positif ? | Justification |
| :--- | :--- | :--- | :--- |
| `app/config.py:9` (`STORAGE_ACCESS_KEY_ID`) | `aws-access-token` | Faux positif (TP) / Vrai secret en réel | Format identique à une clé d'accès AWS (`AKIA...`). Donnée fictive du TP, mais critique en production. |
| `app/config.py:10` (`STORAGE_SECRET_ACCESS_KEY`) | `generic-api-key` | Faux positif (TP) / Vrai secret en réel | Chaîne à forte entropie (`5.13`) associée à un nom de variable sensible (`SECRET_ACCESS_KEY`). |

**Alertes `B105` relevées par Bandit (`bandit -r app wsgi.py`) :**
- `app/config.py:8` : `SECRET_KEY = "vinci-super-secret-key-2026"` (Low)
- `app/config.py:10` : `STORAGE_SECRET_ACCESS_KEY = "<REDACTED>"` (Low)

**Comparaison gitleaks vs Bandit :**
Les deux outils ne trouvent pas exactement les mêmes choses car ils n'utilisent pas la même méthode. `gitleaks` détecte les secrets par motifs connus et entropie dans l'historique Git (il repère la clé AWS ligne 9 et le secret à forte entropie ligne 10, mais rate `SECRET_KEY` ligne 8 à faible entropie). `bandit` analyse le code Python selon les noms de variables (règle `B105` : il repère les variables contenant `SECRET` aux lignes 8 et 10, mais rate `STORAGE_ACCESS_KEY_ID` ligne 9). Les deux outils sont donc complémentaires.

**Preuves :**
- Sortie de `gitleaks detect -v` : ![Preuve gitleaks](images/gitleaks.png)
- Sortie de `bandit -r app wsgi.py` : ![Preuve bandit](images/bandit.png)

### Étape 2 : Procédure de remédiation

l'équipe appliquerait la procédure suivante dans cet ordre :
1. **Révocation immédiate (priorité absolue)** : désactiver/révoquer les clés et jetons exposés auprès du fournisseur, avant même de modifier le code.
2. **Alerte** : prévenir immédiatement le RSSI et le responsable technique du service concerné.
3. **Vérification d'usage frauduleux** : auditer les journaux d'accès, d'authentification et la facturation sur toute la période d'exposition dans le dépôt Git.
4. **Remplacement et externalisation** : générer de nouveaux secrets robustes, les stocker dans un gestionnaire dédié (GitHub Environment Secrets) et les injecter via des variables d'environnement.
5. **Réécriture de l'historique Git (`git filter-repo` ou BFG)** :
   - *Avantages* : supprime la trace en clair du secret dans l'historique accessible du dépôt.
   - *Risques* : modifie tous les SHA de commits (oblige un `git push --force` et oblige chaque membre de l'équipe à réinitialiser sa copie locale).
   - *Ce que cela ne résout pas* : tout clone local, fork ou cache CI existant conserve l'ancien secret. La réécriture de l'historique ne remplace donc jamais la révocation.

### Étape 3 : Externalisation des secrets
- Les valeurs en dur dans `app/config.py` (`SECRET_KEY`, `STORAGE_ACCESS_KEY_ID`, `STORAGE_SECRET_ACCESS_KEY`) ont été remplacées par des appels à `os.environ.get("NOM", "")`.
- Le secret `SECRET_KEY` a été ajouté dans l'environnement GitHub `production` (**Settings > Environments > production > Secrets**) et transmis au conteneur via `-e SECRET_KEY` dans `scripts/deploy.sh` et le bloc `env:` du job `deploy-production` dans `.github/workflows/cd.yml`.
- Vérification : la suite de tests `pytest` passe toujours sans erreur.

**Preuve :**
- Secret `SECRET_KEY` configuré dans GitHub Environments : ![Secret GitHub production](images/jour3-etape3-secret-github.png)
- validation de pytest: ![pytest](images/jour3py.png)

### Étape 4 : gitleaks en CI et en pre-commit
- Le job `secrets` a été ajouté dans `.github/workflows/security.yml` avec `fetch-depth: 0` pour analyser l'intégralité de l'historique Git.
- **Pourquoi le job échoue-t-il même après retrait des secrets ?** Parce que les secrets retirés du code actuel existent toujours dans l'historique des commits précédents (`7c6efff...`). Comme `gitleaks` scanne tout l'historique (`fetch-depth: 0`), il continue de les détecter.
- Un fichier `.gitleaksignore` a donc été ajouté à la racine avec les deux empreintes (`Fingerprint`) et la date de révocation.
- Le hook `gitleaks` a été configuré dans `.pre-commit-config.yaml` et installé via `pre-commit install`. Le test de commit contenant un faux jeton `ghp_...` de 36 caractères a bien été bloqué en local.

**Preuves :**
- Refus du commit par `pre-commit` : ![Refus pre-commit](images/jour3-etape4-precommit.png)
```bash
(.venv) hp@BlackHawk:~/vincitasks$ git add .              
git commit -m "test: faux secret bloque par pre-commit"
[INFO] Initializing environment for https://github.com/gitleaks/gitleaks.
[INFO] Installing environment for https://github.com/gitleaks/gitleaks.
[INFO] Once installed this environment will be reused.
[INFO] This may take a few minutes...
Detect hardcoded secrets.................................................Failed
- hook id: gitleaks
- exit code: 1

○
    │╲
    │ ○
    ○ ░
    ░    gitleaks

Finding:     TOKEN=REDACTED
Secret:      REDACTED
RuleID:      github-pat
Entropy:     3.646439
File:        test-secret.txt
Line:        1
Fingerprint: test-secret.txt:github-pat:1

Finding:     ...GE_ACCESS_KEY_ID = "REDACTED"
Secret:      REDACTED
RuleID:      aws-access-token
Entropy:     3.408695
File:        app/config.py_back
Line:        9
Fingerprint: app/config.py_back:aws-access-token:9

Finding:     STORAGE_SECRET_ACCESS_KEY = "REDACTED"
Secret:      REDACTED
RuleID:      generic-api-key
Entropy:     5.131556
File:        app/config.py_back
Line:        10
Fingerprint: app/config.py_back:generic-api-key:10

Finding:     ...pp/config.py:10` : `STORAGE_SECRET_ACCESS_KEY = "REDACTED"` (Low)
Secret:      REDACTED
RuleID:      generic-api-key
Entropy:     5.131556
File:        RAPPORT.md
Line:        267
Fingerprint: RAPPORT.md:generic-api-key:267

12:11PM INF 1 commits scanned.
12:11PM INF scan completed in 17.5ms
12:11PM WRN leaks found: 4

```
- Activation de code security :  ![code security](images/codesecu.png)

**Validation après nettoyage et masquage des secrets :**
Lors de la tentative de commit, le hook `pre-commit` (`gitleaks`) a bloqué l'opération car il a détecté deux fuites résiduelles : le fichier de sauvegarde `app/config.py_back` (lignes 9 et 10) et la valeur en clair de `STORAGE_SECRET_ACCESS_KEY` recopiée dans `RAPPORT.md` (ligne 267). Après suppression du fichier `app/config.py_back` et masquage du secret par `<REDACTED>` dans le rapport, le commit a été accepté par `gitleaks` et le job CI est passé au vert.

![Preuve gitleaks CI et commit au vert](images/gitleakpass.png) 


- Job `Secrets (gitleaks)` dans GitHub Actions : ![Job gitleaks CI](images/jour3-etape4-gitleaks-ci.png)

### Étape 5 : Durcissement des workflows
Tous les workflows (`.github/workflows/ci.yml`, `cd.yml`, `rollback.yml`, `security.yml`) ont été durcis selon le principe de moindre privilège :
- Ajout de `permissions: {}` au niveau global de chaque workflow, puis attribution explicite des seuls droits requis job par job.
- Ajout de `persist-credentials: false` sur tous les `actions/checkout` ne nécessitant pas d'écrire dans le dépôt.
- Épinglage de `actions/checkout` et `actions/setup-python` sur leur SHA de commit complet (avec la version en commentaire).
- Vérification qu'aucune instruction `run:` n'utilise directement `${{ github.event... }}` (`grep -rn "github\.event" .github/workflows/` sans résultat).

**Preuves :**
- Workflows au vert après durcissement : ![Actions au vert](images/jour3-etape5-actions-vert.png)
- Diff du durcissement (`permissions: {}`, `persist-credentials: false`, SHA) : ![Diff workflows](images/jour3-etape5-diff.png)

```bash
(.venv) hp@BlackHawk:~/vincitasks$ git diff HEAD~1 .github/workflows/
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
         id: repo
@@ -68,7 +72,9 @@ jobs:
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
         id: repo
@@ -68,7 +72,9 @@ jobs:
 
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
         id: repo
@@ -68,7 +72,9 @@ jobs:
 
     steps:
       - name: Checkout des scripts
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
:...skipping...
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
         id: repo
@@ -68,7 +72,9 @@ jobs:
 
     steps:
       - name: Checkout des scripts
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
:
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
     name: Build & Push Image
@@ -19,7 +21,9 @@ jobs:
 
     steps:
       - name: Checkout du code
-        uses: actions/checkout@v4
+        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
+        with:
+          persist-credentials: false
 
       - name: Nom du dépôt en minuscules
:
diff --git a/.github/workflows/cd.yml b/.github/workflows/cd.yml
index 0682df5..d8c6d4b 100644
--- a/.github/workflows/cd.yml
+++ b/.github/workflows/cd.yml
@@ -6,6 +6,8 @@ on:
     tags:
       - "v*.*.*"
 
+permissions: {}
+
 jobs:
   image:
```

### Étape 6 : Dependabot

- J'ai ajouté `.github/dependabot.yml` pour obtenir chaque semaine des mises à jour des dépendances `pip`, des actions GitHub et des images Docker.
- J'ai configuré les trois écosystèmes demandés sur une fréquence hebdomadaire.
- Les PR Dependabot sont observées depuis l'onglet **Pull requests**, sans les fusionner pour l'instant.

**Preuve :**
- PR Dependabot : ![Dependabot](images/jour3-etape6-dependabot.png)

- PR Dependabot : ![Dependabot PR](images/jour3-etape6-dependabot1.png)
### Étape 7 : Pipeline de sécurité

J'ai complété `.github/workflows/security.yml` avec les déclencheurs `push` sur `main`, `pull_request` vers `main`, exécution planifiée hebdomadaire et `workflow_dispatch`. J'ai ajouté les jobs suivants :

- `secrets` : Gitleaks avec historique complet.
- `sast` : Semgrep avec les configurations `p/python` et `p/owasp-top-ten`, puis publication SARIF vers Code Scanning.
- `bandit` : analyse bloquante des anomalies de niveau moyen ou supérieur.
- `sca` : `pip-audit` sur `requirements.txt` et Trivy sur le système de fichiers.
- `image` : construction de l'image, scan Trivy avec seuil `HIGH,CRITICAL` et génération d'un SBOM CycloneDX conservé 90 jours.

**Résultats obtenus après l'exécution GitHub :**

| Outil | Résultat attendu | Sévérité | Fichier / composant | Statut |
| :--- | :--- | :--- | :--- | :--- |
| Gitleaks | Aucun nouveau secret après scan complet | Critique | Historique Git | À confirmer avec la capture du job |
| Semgrep | Résultats Semgrep à relever dans Code scanning | Moyenne+ | Code applicatif | À confirmer avec la capture du job |
| Bandit | B108 : utilisation du répertoire temporaire `/tmp/vincitasks.db` | Moyenne | `app/config.py`, `DB_PATH` | Bloquant — échec du job |
| pip-audit | 25 vulnérabilités connues dans 4 paquets | Sévérité à relever depuis les CVE | `requirements.txt` | Bloquant — échec du job |
| Trivy | Résultat du scan système de fichiers à relever | Haute/Critique | Dépendances et système de fichiers | À confirmer avec la capture du scan |

**Preuves :**
- Exécution complète du workflow Security : ![Workflow Security](images/jour3-etape7-security-actions.png)
- Résultats Gitleaks : ![Gitleaks](images/jour3-etape7-secrets.png)
- Résultats Semgrep : ![Semgrep](images/jour3-etape7-semgrep.png)
- Résultats Bandit : ![Bandit](images/jour3-etape7-bandit.png)
- Résultats Bandit après remédiation : ![Bandit vert](images/jour3-etape9-bandit-vert.png)
- Résultats pip-audit et Trivy : ![SCA](images/jour3-etape7-sca.png)
- Résultats du scan d'image et du SBOM : ![Image et SBOM](images/jour3-etape7-image-sbom.png)
- Résumé Trivy de l'image : ![Résumé Trivy](images/jour3-etape7-image-sbom1.png)


Le job Bandit a échoué avec une anomalie `B108` de sévérité moyenne. Bandit signale l'utilisation de `/tmp/vincitasks.db` dans `app/config.py` comme emplacement temporaire codé en dur. L'identifiant CWE associé est `CWE-377` (utilisation incorrecte d'un répertoire temporaire). Cette anomalie est bloquante car elle atteint le seuil moyen demandé par la configuration `--severity-level medium`.

Le job SCA a également échoué dans son étape `pip-audit -r requirements.txt`. Le rapport GitHub indique 25 vulnérabilités connues dans 4 paquets. Les paquets concernés sont Flask, Werkzeug, Jinja2 et requests. Les versions corrigées proposées par pip-audit sont respectivement incluses dans le résultat GitHub et doivent être recopiées dans `requirements.txt` lors de l'Étape 10.

Le job Image a échoué lors du scan Trivy avec `total: 11 (HIGH: 11, CRITICAL: 0)`. Les vulnérabilités visibles concernent notamment les composants Debian `libc-bin`, `libc6`, `libssl3`, `login.defs`, `openssl` et `openssl-provider-legacy`. Les CVE visibles dans la capture comprennent notamment `CVE-2026-136270`, `CVE-2026-107494`, `CVE-2026-124709`, `CVE-2026-124851`, `CVE-2026-150246`, `CVE-2026-167494` et plusieurs occurrences récurrentes de `CVE-2026-107494`. Trivy indique des versions corrigées sur certaines bibliothèques, notamment `libc6` en `2.41-12+deb13u6`, `libssl3` en `3.5.10-1+deb13u1` et `login.defs` en `1.5.7+dfsg-1`.

Le résumé rapporte 11 vulnérabilités sur l'image `vincitasks:test`, de base Debian 13, et aucune vulnérabilité Python supplémentaire sur les paquets Python affichés dans ce résumé. L'étape de génération du SBOM a malgré tout été prévue pour produire `vincitasks-sbom.cdx.json`, puis archiver cet artifact avec une conservation de 90 jours.

**Correction de la vulnérabilité système de l'image :**

Le scan initial de l'image a montré que le `Dockerfile` utilisait une base Debian qui pouvait contenir des paquets système vulnérables même lorsque les dépendances Python étaient mises à jour. J'ai donc ajouté, dans l'image finale, une mise à jour système avant la copie de l'application :

```dockerfile
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
```

Cette modification a été validée avec le commit `3420036 fix(securite): mettre a jour les paquets systeme de l'image`. Le scan GitHub Actions suivant a terminé avec succès : le tableau Trivy affiche `vincitasks:test (debian 13)` et les paquets Python analysés, tous avec `0` vulnérabilité. Le job `Image (Trivy + SBOM)` est donc devenu vert dans GitHub Actions.

**Preuve GitHub après correction :**
- Capture du scan image vert : ![Image Trivy verte](images/jour3-etape12-image-trivy.png)
- Exécution vérifiée : workflow `Security`, branche `fix/securite`, tous les jobs verts, dont `Image (Trivy + SBOM)`.
- SBOM téléchargé depuis GitHub Actions : `vincitasks-sbom.cdx.json`.
- Validation du SBOM : format `CycloneDX` version `1.7`, `104` composants, image `vincitasks:test`, système `Debian 13.8`, généré avec Trivy `0.77.0`.

**Détail visible dans pip-audit :**
- Flask : versions installées `3.0.3`, `Fix Versions : 3.1.3`
- Werkzeug : versions installées `3.0.3`, `Fix Versions : 3.1.6`
- Jinja2 : versions installées `3.1.4`, `Fix Versions : 3.1.6`
- requests : versions installées `2.31.0`, `Fix Versions : 2.32.4` ou supérieure

Ces informations doivent être confirmées avec les identifiants CVE exacts issus du rapport pip-audit ou des PR Dependabot avant les modifications finales.

### Étape 8 : Contrôles obligatoires

J'ai configuré la branche `main` comme branche protégée. J'ai ajouté les jobs `secrets`, `bandit`, `sca` et `image` comme status checks obligatoires. J'ai également exigé une pull request avec l'approbation d'une personne distincte de l'auteur avant toute fusion destinée à la production.

**Preuve :**
- Règle de protection de la branche `main` : ![Branch protection](images/jour3-etape8-branch-protection.png)
- Résultat du workflow associé à la vérification des status checks : ![Status checks](images/jour3-etape8-status-checks.png)

La pull request `feat(securite): ajouter les contrôles Jour 3` ouvre la branche `jour3/etape1` vers `main` et affiche trois contrôles requis en échec : `Security / Image (Trivy + SBOM)`, `Security / SAST (Bandit)` et `Security / SCA (pip-audit + Trivy)`. Les contrôles CI restent réussis : lint Ruff et tests Python 3.11 / 3.12. Ces résultats bloquent actuellement le bouton de fusion, ce qui confirme que les contrôles obligatoires de sécurité sont appliqués sur la branche `main`.

### Étape 9 : Corrections de non-régression

J'ai placé les corrections dans `app/routes.py` et `wsgi.py`, accompagnées de tests dans `tests/test_security.py`. Elles ont été développées sur une branche dédiée `fix/securite`, puis validées par les tests.

| Vulnérabilité corrigée | Ancien code | Nouveau code | Test de non-régression | Résultat local |
| :--- | :--- | :--- | :--- | :--- |
| Injection SQL dans la recherche | J'avais concaténé `q` dans la requête SQL | J'utilise maintenant un paramètre lié `?` avec `f"%{q}%"` | `test_search_does_not_execute_sql_injection_payload` | Test réussi après correction |
| Désérialisation YAML dangereuse | J'utilisais `yaml.Loader` avec `yaml.load` | J'utilise maintenant `yaml.safe_load` avec gestion des erreurs | `test_yaml_import_rejects_python_object_payload` | Test réussi après correction |
| Serveur de développement | J'avais activé `host="0.0.0.0"` et `debug=True` | J'utilise maintenant `host="127.0.0.1"` et `debug=False` | `test_wsgi_server_is_not_debug_or_public` | Test réussi après correction |
| Chemin de base SQLite temporaire | J'utilisais `/tmp/vincitasks.db` | J'utilise `vincitasks.db` en local et `/app/data/vincitasks.db` dans l'image Docker avec le dossier créé pour l'utilisateur non-root | `test_database_path_is_not_hardcoded_in_tmp` | Test réussi après correction |

Validation locale après correction : `12 passed` avec `pytest -q`; `ruff check` termine sans erreur. Gitleaks local termine avec `53 commits scanned` et `no leaks found`. Bandit ne remonte plus l'anomalie `B108` sur `/tmp/vincitasks.db`.

**Preuves à ajouter :**
- Échec initial des tests de non-régression sur l'ancien code : ![Tests en échec](images/jour3-etape9-tests-rouge.png)
- Tests verts après les corrections : ![Tests verts](images/jour3-etape9-tests-vert.png)
- Tests verts après les corrections : ![Tests](images/jour3-etape9-tests1-vert.png)
- Tests verts après les corrections : ![Tests verts](images/jour3-etape9-tests2-vert.png)
- Résultats Bandit après correction : ![Bandit vert](images/jour3-etape9-bandit-vert.png)

```bash
(.venv) hp@BlackHawk:~/vincitasks$ git add .                                            
git diff --cached --stat
git commit -m "docs: ajouter les preuves des tests Jour 3"
git push
 RAPPORT.md                          |   3 +++
 images/jour3-etape9-bandit-vert.png | Bin 0 -> 187957 bytes
 images/jour3-etape9-tests-vert.png  | Bin 0 -> 13070 bytes
 images/jour3-etape9-tests1-vert.png | Bin 0 -> 54709 bytes
 images/jour3-etape9-tests2-vert.png | Bin 0 -> 17126 bytes
 5 files changed, 3 insertions(+)
Detect hardcoded secrets.................................................Passed
[fix/securite 74bb0d1] docs: ajouter les preuves des tests Jour 3
 5 files changed, 3 insertions(+)
 create mode 100644 images/jour3-etape9-bandit-vert.png
 create mode 100644 images/jour3-etape9-tests-vert.png
 create mode 100644 images/jour3-etape9-tests1-vert.png
 create mode 100644 images/jour3-etape9-tests2-vert.png
Enumerating objects: 11, done.
Counting objects: 100% (11/11), done.
Delta compression using up to 4 threads
Compressing objects: 100% (8/8), done.
Writing objects: 100% (8/8), 246.82 KiB | 2.07 MiB/s, done.
Total 8 (delta 3), reused 0 (delta 0), pack-reused 0
remote: Resolving deltas: 100% (3/3), completed with 3 local objects.
remote: 
remote: GitHub found 27 vulnerabilities on landry-sossa/vincitasts's default branch (25 moderate, 2 low). To find out more, visit:
remote:      https://github.com/landry-sossa/vincitasts/security/dependabot
remote: 
To github.com:landry-sossa/vincitasts.git
   3a57569..74bb0d1  fix/securite -> fix/securite
```

### Étape 10 : Mise à jour des dépendances

J'ai utilisé les sorties `pip-audit` et les PR Dependabot pour déterminer les dépendances à mettre à jour. J'ai vérifié les nouvelles versions avec la suite de tests et consigné les CVE corrigées dans le tableau ci-dessous.

| Dépendance | Ancienne version | Nouvelle version | CVE corrigée | Résultat des tests |
| :--- | :--- | :--- | :--- | :--- |
| Flask | 3.0.3 | 3.1.3 | PYSEC-2026-2151 | 12 tests réussis |
| Werkzeug | 3.0.3 | 3.1.9 | PYSEC-2026-2045, PYSEC-2026-1860, PYSEC-2026-2046, PYSEC-2026-2044, PYSEC-2026-2320, PYSEC-2026-3417, PYSEC-2026-4312 | 12 tests réussis |
| Jinja2 | 3.1.4 | 3.1.6 | PYSEC-2026-1475, PYSEC-2026-1472, PYSEC-2026-1471 | 12 tests réussis |
| requests | 2.31.0 | 2.33.0 | PYSEC-2026-1873, PYSEC-2026-1872, PYSEC-2026-2275 | 12 tests réussis |

**Preuves :**
- Sortie `pip-audit` : ![pip-audit](images/jour3-etape10-pip-audit.png)
- Validation des tests après mise à jour : ![Tests après mise à jour](images/jour3-etape10-tests.png)

Validation locale : `./.venv/bin/python -m pip_audit -r requirements.txt` a terminé avec `No known vulnerabilities found`. La suite `./.venv/bin/pytest -q` a terminé avec `12 passed in 0.96s` sous Python 3.12.3.

### Étape 11 : Exception Trivy

J'ai créé `.trivyignore`. Comme aucune vulnérabilité exacte n'a encore été validée par une exécution complète de Trivy, j'ai placé une exception fictive commentée pour démontrer le format attendu sans masquer une CVE réelle.

Une exception réelle précise l'identifiant CVE, la justification, le responsable validant au nom du RSSI et une date d'expiration limitée à 30 jours maximum.

**Preuve :**
- Contenu de `.trivyignore` : ![Exception Trivy](images/jour3-etape11-trivyignore.png)

### Étape 12 : Matrice de conformité PSSI

**Preuve :**
- Synthèse de la matrice : ![Matrice PSSI](images/jour3-etape12-matrice-pssi.png)

| Réf. | Contrôle automatisé | Où dans le pipeline | Preuve produite | Limite ou risque résiduel |
| :--- | :--- | :--- | :--- | :--- |
| R1 | Gitleaks sur l'historique et hook pré-commit | `security.yml`, `.pre-commit-config.yaml` | Scan local : aucun secret résiduel trouvé | Révocation réelle, vérification des journaux et nettoyage des clones restent manuels |
| R2 | Protection de branche et revue obligatoire | GitHub Settings > Branches | Capture de la règle configurée | La revue dépend de la configuration effective des protections de branche |
| R3 | pip-audit et Trivy image / système de fichiers | Jobs `sca` et `image` | SCA vert et scan image vert après correction | Une exception peut masquer une CVE; les dépendances non corrigibles exigent une décision RSSI |
| R4 | Semgrep, SARIF, Bandit | Job `sast` et job `bandit` | Workflow GitHub vert après les corrections | Les anomalies moyennes+ sont bloquantes; le SAST ne détecte pas toute vulnérabilité |
| R5 | Image Trivy, utilisateur non-root UID 10001, base `python:3.12-slim` | Job `image`, `Dockerfile` | Scan Trivy vert : aucune vulnérabilité affichée dans l'image corrigée | Le maintien des mises à jour système reste nécessaire à chaque reconstruction |
| R6 | Génération et archivage CycloneDX | Job `image` | SBOM `vincitasks-sbom.cdx.json` téléchargé depuis GitHub Actions : CycloneDX 1.7, 104 composants | Conservation des artifacts dépend des réglages GitHub |
| R7 | `permissions: {}` / droits job par job / secrets d'environnement | Tous les workflows | Diff des workflows | Coffre externe réel à documenter selon l'infrastructure |
| R8 | `.trivyignore` commenté avec format d'exception | Trivy | Fichier d'exception | Exception fictive actuelle; une dérogation réelle doit être validée et limitée à 30 jours |
| R9 | Non couverte | Aucun job DAST configuré actuellement | Proposition : ajouter ZAP ou test HTTP sur la recette avant déploiement production | La recette peut encore être déployée sans test dynamique |
| R10 | Journaux GitHub Actions et artifacts | Jobs CI / sécurité | Actions logs, JUnit, SARIF, SBOM | Conserver une politique GitHub/organisation d'au moins 90 jours |

## Jour 4 DAST, non-régression, performance du pipeline
