USE mediatheque_plus;

-- DEMONSTRATION D'UN PRET VALIDE
-- Choisir un exemplaire disponible (ici l'exemplaire 8) et un adhérent actif (ici l'adhérent 4).
-- Les vérifications sont faites avant l'insertion. En application, exécuter ces étapes dans une transaction
-- et arrêter avec ROLLBACK si une vérification échoue.

START TRANSACTION;

SELECT id_adherent, statut
FROM ADHERENT
WHERE id_adherent = 4 AND statut = 'actif'
FOR UPDATE;

SELECT c.quota_emprunts, COUNT(e.id_emprunt) AS prets_actifs
FROM ADHERENT a
JOIN CATEGORIE c ON c.id_categorie = a.id_categorie
LEFT JOIN EMPRUNT e ON e.id_adherent = a.id_adherent AND e.date_retour IS NULL
WHERE a.id_adherent = 4
GROUP BY c.quota_emprunts
FOR UPDATE;

SELECT id_exemplaire, statut_exemplaire
FROM EXEMPLAIRE
WHERE id_exemplaire = 8 AND statut_exemplaire = 'disponible'
FOR UPDATE;

INSERT INTO EMPRUNT
(id_adherent, id_exemplaire, id_employe, date_emprunt, date_echeance)
VALUES (4, 8, 2, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL 28 DAY));

UPDATE EXEMPLAIRE
SET statut_exemplaire = 'emprunte'
WHERE id_exemplaire = 8 AND statut_exemplaire = 'disponible';

COMMIT;

-- DEMONSTRATION D'UN RETOUR
-- Le prêt créé ci-dessus est le plus récent pour l'exemplaire 8.
-- La pénalité est de 0,50 euro par jour de retard.

START TRANSACTION;

SET @id_pret_retour = (
    SELECT id_emprunt
    FROM EMPRUNT
    WHERE id_exemplaire = 8 AND date_retour IS NULL
    ORDER BY id_emprunt DESC
    LIMIT 1
);

UPDATE EMPRUNT
SET date_retour = CURRENT_DATE
WHERE id_emprunt = @id_pret_retour AND date_retour IS NULL;

UPDATE EXEMPLAIRE
SET statut_exemplaire = 'disponible'
WHERE id_exemplaire = 8 AND statut_exemplaire = 'emprunte';

INSERT INTO PENALITE (id_emprunt, montant, date_creation, statut_paiement)
SELECT id_emprunt,
       GREATEST(DATEDIFF(date_retour, date_echeance), 0) * 0.50,
       CURRENT_DATE,
       'a_payer'
FROM EMPRUNT
WHERE id_emprunt = @id_pret_retour
  AND date_retour > date_echeance
  AND NOT EXISTS (SELECT 1 FROM PENALITE p WHERE p.id_emprunt = @id_pret_retour);

COMMIT;

-- DEMONSTRATION D'UN ROLLBACK OBSERVABLE
-- La modification ci-dessous est annulée. Après ROLLBACK, le statut reste inchangé.

SELECT statut_exemplaire FROM EXEMPLAIRE WHERE id_exemplaire = 8;

START TRANSACTION;
UPDATE EXEMPLAIRE
SET statut_exemplaire = 'maintenance'
WHERE id_exemplaire = 8;
SELECT statut_exemplaire FROM EXEMPLAIRE WHERE id_exemplaire = 8;
ROLLBACK;

SELECT statut_exemplaire FROM EXEMPLAIRE WHERE id_exemplaire = 8;

-- Contrôles à réaliser dans une application :
-- 1. Adhérent existant et actif.
-- 2. Nombre de prêts actifs inférieur au quota.
-- 3. Exemplaire existant et disponible.
-- 4. Employé existant.
-- 5. Si une étape échoue : ROLLBACK et aucun changement ne doit rester.
-- 6. Le retour ne doit modifier qu'un prêt dont date_retour est NULL.
-- 7. La contrainte UNIQUE sur PENALITE.id_emprunt empêche une pénalité en double.
