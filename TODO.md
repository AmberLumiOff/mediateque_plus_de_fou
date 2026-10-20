# TODO — Projet Médiathèque+

## 1. Analyse et modélisation
- [ ] Identifier les entités et leurs attributs.
- [ ] Réaliser le MCD avec les associations et les cardinalités.
- [ ] Réaliser le modèle relationnel (MLD).
- [ ] Définir les clés primaires (PK) et étrangères (FK).
- [ ] Identifier les relations plusieurs-à-plusieurs.
- [ ] Expliquer la normalisation et présenter au moins 3 dépendances fonctionnelles.
- [ ] Documenter les hypothèses et les règles métier.

## 2. Création et alimentation de la base
- [ ] Créer la base de données `mediatheque_plus`.
- [ ] Créer le script SQL de création des tables.
- [ ] Définir les PK, FK, `NOT NULL`, `UNIQUE` et `CHECK` pertinents.
- [ ] Ajouter les index nécessaires.
- [ ] Créer le script SQL d'insertion des données de test.
- [ ] Insérer plusieurs agences, œuvres, éditions, auteurs, catégories, exemplaires, adhérents et employés.
- [ ] Prévoir des prêts actifs et clôturés.
- [ ] Ajouter des prêts en retard.
- [ ] Ajouter un exemplaire en maintenance.
- [ ] Ajouter une réservation en attente.
- [ ] Ajouter une œuvre sans emprunt.
- [ ] Vérifier la cohérence des données et des contraintes.

## 3. Requêtes SQL avancées
- [ ] Q1 — Trouver les adhérents ayant plus d'emprunts que la moyenne de leur catégorie.
- [ ] Q2 — Identifier les œuvres jamais empruntées en distinguant celles sans exemplaire de celles dont les exemplaires n'ont jamais été empruntés.
- [ ] Q3 — Afficher les prêts en retard, les adhérents, les échéances, les jours de retard et les pénalités indicatives.
- [ ] Q4 — Calculer l'activité des agences sur une période définie.
- [ ] Q5 — Classer les œuvres par nombre d'emprunts avec `RANK()` ou `ROW_NUMBER()`.
- [ ] Q6 — Afficher les réservations en attente, leur rang dans la file et les exemplaires disponibles.
- [ ] Q7 — Comparer les emprunts mensuels au mois précédent avec une fonction de fenêtre.
- [ ] Q8 — Identifier les adhérents ayant plusieurs retours en retard selon un seuil explicite.
- [ ] Q9 — Détecter les incohérences entre les statuts des exemplaires et leurs prêts actifs.
- [ ] Q10 — Créer un tableau de bord par agence avec plusieurs indicateurs sans double comptage.
- [ ] Vérifier que 3 requêtes impliquent au moins 5 tables.
- [ ] Vérifier qu'au moins 4 requêtes utilisent des sous-requêtes ou des CTE, dont 2 avec CTE.
- [ ] Vérifier qu'au moins 3 requêtes utilisent des fonctions de fenêtre.
- [ ] Tester les 10 requêtes et conserver les résultats.
- [ ] Vérifier l'absence de doublons dans les agrégations.

## 4. Transactions et règles métier
- [ ] Définir les contrôles préalables à un prêt : adhérent actif, quota respecté et exemplaire disponible.
- [ ] Écrire la transaction de création d'un prêt.
- [ ] Mettre à jour le statut de l'exemplaire dans la même transaction.
- [ ] Écrire la transaction de retour.
- [ ] Clôturer le prêt et mettre à jour le statut de l'exemplaire.
- [ ] Calculer et enregistrer les pénalités éventuelles.
- [ ] Empêcher le traitement multiple d'un même retour ou d'une même pénalité.
- [ ] Utiliser `START TRANSACTION`, `COMMIT` et `ROLLBACK`.
- [ ] Démontrer un `COMMIT`.
- [ ] Démontrer un `ROLLBACK` observable.
- [ ] Documenter le comportement en cas d'échec d'une opération.

## 5. Administration et sécurité
- [ ] Créer le rôle ou compte administrateur technique.
- [ ] Créer le rôle ou compte responsable d'agence.
- [ ] Créer le rôle ou compte agent de prêt.
- [ ] Créer le rôle ou compte analyste.
- [ ] Appliquer le principe du moindre privilège.
- [ ] Limiter les droits de l'agent aux opérations courantes.
- [ ] Créer une vue dédiée à l'analyste.
- [ ] Accorder un accès en lecture seule à l'analyste.
- [ ] Écrire les commandes `GRANT` et `REVOKE`.
- [ ] Tester au moins un accès autorisé.
- [ ] Tester au moins un accès refusé.
- [ ] Documenter les rôles et les permissions.

## 6. Sauvegarde et restauration
- [ ] Créer une sauvegarde avec `mysqldump` ou un outil équivalent.
- [ ] Conserver le fichier de sauvegarde.
- [ ] Créer une base distincte pour la restauration.
- [ ] Restaurer la sauvegarde dans cette base.
- [ ] Vérifier la présence des tables.
- [ ] Comparer quelques comptages de données.
- [ ] Exécuter au moins une requête métier sur la base restaurée.
- [ ] Conserver les preuves et les commandes de restauration.

## 7. Documentation et livraison
- [ ] Rédiger le `README.md`.
- [ ] Préciser la version de MySQL utilisée.
- [ ] Documenter l'ordre d'exécution des scripts.
- [ ] Expliquer les choix de conception et les hypothèses métier.
- [ ] Décrire les limites connues et les fonctionnalités simplifiées.
- [ ] Lister les comptes de test et leurs droits sans inclure de mots de passe réels.
- [ ] Vérifier la présence du MCD et du MLD.
- [ ] Vérifier la présence des scripts de création et d'insertion.
- [ ] Vérifier la présence des 10 requêtes et de leurs résultats de test.
- [ ] Vérifier la démonstration des transactions.
- [ ] Vérifier les scripts de sécurité et la définition de la vue.
- [ ] Vérifier la sauvegarde et la preuve de restauration.
- [ ] Effectuer un test complet depuis une base vide.
- [ ] Préparer les captures d'écran ou preuves d'exécution.
- [ ] Vérifier que tous les livrables demandés sont prêts.

## 8. Organisation des fichiers

- [ ] Créer le dossier `docs/` pour le MCD, le MLD et la documentation.
- [ ] Créer le dossier `sql/` pour les scripts SQL.
- [ ] Créer le dossier `tests/` pour les tests et leurs résultats.
- [ ] Créer le dossier `sauvegardes/` pour les sauvegardes.
- [ ] Vérifier que le projet est correctement organisé avant la remise.

## Ordre de réalisation conseillé

1. Analyse et modélisation.
2. Création des tables et contraintes.
3. Insertion des données de test.
4. Requêtes SQL avancées.
5. Transactions et règles métier.
6. Administration et sécurité.
7. Sauvegarde et restauration.
8. Documentation et vérification finale.
