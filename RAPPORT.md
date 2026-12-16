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

![Badge CI](images/badge-ci.png)

### Difficultés rencontrées

## Jour 2 – Build, versionnement et déploiement continu

## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)

## Jour 4 – DAST, non-régression, performance du pipeline
