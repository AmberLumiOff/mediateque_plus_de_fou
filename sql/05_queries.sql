USE mediatheque_plus;

-- Q1 — Adhérents ayant plus d'emprunts que la moyenne de leur catégorie.
WITH emprunts_adherent AS (
    SELECT a.id_adherent, a.nom_adherent, a.prenom_adherent, a.id_categorie,
           COUNT(e.id_emprunt) AS total_emprunts
    FROM ADHERENT a
    LEFT JOIN EMPRUNT e ON e.id_adherent = a.id_adherent
    GROUP BY a.id_adherent, a.nom_adherent, a.prenom_adherent, a.id_categorie
)
SELECT ea.*
FROM emprunts_adherent ea
WHERE ea.total_emprunts > (
    SELECT AVG(ea2.total_emprunts)
    FROM emprunts_adherent ea2
    WHERE ea2.id_categorie = ea.id_categorie
);

-- Q2 — Œuvres jamais empruntées, avec distinction selon les exemplaires.
SELECT o.id_oeuvre, o.titre,
       CASE
         WHEN COUNT(DISTINCT ex.id_exemplaire) = 0 THEN 'Aucun exemplaire'
         ELSE 'Exemplaires jamais empruntés'
       END AS situation,
       COUNT(DISTINCT ex.id_exemplaire) AS nombre_exemplaires
FROM OEUVRE o
LEFT JOIN EDITION ed ON ed.id_oeuvre = o.id_oeuvre
LEFT JOIN EXEMPLAIRE ex ON ex.id_edition = ed.id_edition
LEFT JOIN EMPRUNT em ON em.id_exemplaire = ex.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
HAVING COUNT(em.id_emprunt) = 0;

-- Q3 — Prêts actifs en retard et pénalité indicative.
SELECT em.id_emprunt, a.nom_adherent, a.prenom_adherent, o.titre,
       em.date_echeance,
       DATEDIFF(CURRENT_DATE, em.date_echeance) AS jours_retard,
       ROUND(DATEDIFF(CURRENT_DATE, em.date_echeance) * 0.50, 2) AS penalite_indicative
FROM EMPRUNT em
JOIN ADHERENT a ON a.id_adherent = em.id_adherent
JOIN EXEMPLAIRE ex ON ex.id_exemplaire = em.id_exemplaire
JOIN EDITION ed ON ed.id_edition = ex.id_edition
JOIN OEUVRE o ON o.id_oeuvre = ed.id_oeuvre
WHERE em.date_retour IS NULL
  AND em.date_echeance < CURRENT_DATE
ORDER BY jours_retard DESC;

-- Q4 — Activité des agences sur une période.
-- L'agence d'activité est celle de l'employé ayant enregistré le prêt.
SET @date_debut = '2026-01-01';
SET @date_fin = '2026-12-31';

WITH inventaire AS (
    SELECT id_agence, COUNT(*) AS nombre_exemplaires
    FROM EXEMPLAIRE
    GROUP BY id_agence
),
activite AS (
    SELECT e.id_agence, COUNT(em.id_emprunt) AS nombre_emprunts
    FROM EMPLOYE e
    LEFT JOIN EMPRUNT em
      ON em.id_employe = e.id_employe
     AND em.date_emprunt BETWEEN @date_debut AND @date_fin
    GROUP BY e.id_agence
)
SELECT ag.nom_agence,
       COALESCE(i.nombre_exemplaires, 0) AS nombre_exemplaires,
       COALESCE(ac.nombre_emprunts, 0) AS nombre_emprunts
FROM AGENCE ag
LEFT JOIN inventaire i ON i.id_agence = ag.id_agence
LEFT JOIN activite ac ON ac.id_agence = ag.id_agence
ORDER BY ag.nom_agence;

-- Q5 — Classement des œuvres par nombre d'emprunts.
SELECT o.id_oeuvre, o.titre, COUNT(em.id_emprunt) AS nombre_emprunts,
       RANK() OVER (ORDER BY COUNT(em.id_emprunt) DESC) AS rang_oeuvre
FROM OEUVRE o
LEFT JOIN EDITION ed ON ed.id_oeuvre = o.id_oeuvre
LEFT JOIN EXEMPLAIRE ex ON ex.id_edition = ed.id_edition
LEFT JOIN EMPRUNT em ON em.id_exemplaire = ex.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
ORDER BY rang_oeuvre, o.titre;

-- Q6 — Réservations en attente, rang dans la file et exemplaires disponibles.
WITH file_attente AS (
    SELECT r.id_reservation, r.id_oeuvre, r.id_adherent, r.date_reservation,
           ROW_NUMBER() OVER (
             PARTITION BY r.id_oeuvre
             ORDER BY r.date_reservation, r.id_reservation
           ) AS rang_file
    FROM RESERVATION r
    WHERE r.statut_reservation = 'attente'
      AND (r.date_expiration IS NULL OR r.date_expiration >= CURRENT_DATE)
),
disponibles AS (
    SELECT ed.id_oeuvre, COUNT(ex.id_exemplaire) AS exemplaires_disponibles
    FROM EDITION ed
    JOIN EXEMPLAIRE ex ON ex.id_edition = ed.id_edition
    WHERE ex.statut_exemplaire = 'disponible'
    GROUP BY ed.id_oeuvre
)
SELECT f.id_reservation, o.titre, a.nom_adherent, a.prenom_adherent,
       f.rang_file, COALESCE(d.exemplaires_disponibles, 0) AS exemplaires_disponibles
FROM file_attente f
JOIN OEUVRE o ON o.id_oeuvre = f.id_oeuvre
JOIN ADHERENT a ON a.id_adherent = f.id_adherent
LEFT JOIN disponibles d ON d.id_oeuvre = f.id_oeuvre
ORDER BY o.titre, f.rang_file;

-- Q7 — Évolution mensuelle comparée au mois précédent.
WITH mensuel AS (
    SELECT DATE_FORMAT(date_emprunt, '%Y-%m') AS mois,
           COUNT(*) AS nombre_emprunts
    FROM EMPRUNT
    GROUP BY DATE_FORMAT(date_emprunt, '%Y-%m')
)
SELECT mois, nombre_emprunts,
       LAG(nombre_emprunts) OVER (ORDER BY mois) AS emprunts_mois_precedent,
       nombre_emprunts - COALESCE(LAG(nombre_emprunts) OVER (ORDER BY mois), 0) AS evolution
FROM mensuel
ORDER BY mois;

-- Q8 — Adhérents avec au moins deux retours en retard.
SET @seuil_retards = 2;

SELECT a.id_adherent, a.nom_adherent, a.prenom_adherent,
       COUNT(*) AS nombre_retours_en_retard
FROM ADHERENT a
JOIN EMPRUNT em ON em.id_adherent = a.id_adherent
WHERE em.date_retour IS NOT NULL
  AND em.date_retour > em.date_echeance
GROUP BY a.id_adherent, a.nom_adherent, a.prenom_adherent
HAVING COUNT(*) >= @seuil_retards;

-- Q9 — Incohérences entre statut d'exemplaire et prêts actifs.
SELECT ex.id_exemplaire, ex.code_barres, ex.statut_exemplaire,
       COUNT(em.id_emprunt) AS nombre_prets_actifs
FROM EXEMPLAIRE ex
LEFT JOIN EMPRUNT em
  ON em.id_exemplaire = ex.id_exemplaire
 AND em.date_retour IS NULL
GROUP BY ex.id_exemplaire, ex.code_barres, ex.statut_exemplaire
HAVING
    (ex.statut_exemplaire = 'emprunte' AND COUNT(em.id_emprunt) <> 1)
 OR (ex.statut_exemplaire <> 'emprunte' AND COUNT(em.id_emprunt) > 0);

-- Q10 — Tableau de bord par agence sans double comptage.
WITH inventaire AS (
    SELECT id_agence,
           COUNT(*) AS total_exemplaires,
           SUM(statut_exemplaire = 'disponible') AS disponibles,
           SUM(statut_exemplaire = 'maintenance') AS maintenance,
           SUM(statut_exemplaire = 'emprunte') AS empruntes
    FROM EXEMPLAIRE
    GROUP BY id_agence
),
prets AS (
    SELECT e.id_agence, COUNT(em.id_emprunt) AS total_emprunts,
           SUM(em.date_retour IS NULL) AS prets_actifs
    FROM EMPLOYE e
    LEFT JOIN EMPRUNT em ON em.id_employe = e.id_employe
    GROUP BY e.id_agence
),
reservations AS (
    SELECT COUNT(*) AS reservations_en_attente
    FROM RESERVATION
    WHERE statut_reservation = 'attente'
)
SELECT ag.nom_agence,
       COALESCE(i.total_exemplaires, 0) AS total_exemplaires,
       COALESCE(i.disponibles, 0) AS disponibles,
       COALESCE(i.maintenance, 0) AS maintenance,
       COALESCE(i.empruntes, 0) AS exemplaires_empruntes,
       COALESCE(p.total_emprunts, 0) AS total_emprunts,
       COALESCE(p.prets_actifs, 0) AS prets_actifs,
       r.reservations_en_attente AS reservations_en_attente_reseau
FROM AGENCE ag
LEFT JOIN inventaire i ON i.id_agence = ag.id_agence
LEFT JOIN prets p ON p.id_agence = ag.id_agence
CROSS JOIN reservations r
ORDER BY ag.nom_agence;
