# Pipeline CI/CD

Ce projet a pour objectif de créer une pipeline CI/CD from scratch en respectant
l'ensemble du cycle de livraison.

## Cycle du pipeline

1. **Récupération du code**  
   Le pipeline récupère la dernière version du projet depuis le dépôt Git.

2. **Validation**  
   Le code est vérifié avant de passer aux étapes suivantes.

3. **Tests**  
   Les tests automatisés permettent de vérifier que le projet fonctionne
   correctement.

4. **Construction**  
   Le projet est compilé ou construit afin de produire un livrable.

5. **Déploiement**  
   Le livrable validé est déployé dans l'environnement cible.

## Objectif

L'objectif est d'automatiser les opérations de développement, de test, de
construction et de déploiement afin d'obtenir un processus simple, reproductible
et fiable.
