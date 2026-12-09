
-- Q1 : Liste des adhérents triée par nom et prénom
SELECT nom_adherent, prenom_adherent, email
FROM ADHERENT
ORDER BY nom_adherent, prenom_adherent;

-- Q2 : Adhérents avec leur catégorie, quota et durée de prêt
SELECT
    a.nom_adherent,
    a.prenom_adherent,
    ca.libelle,
    ca.quota_emprunts,
    ca.duree_pret
FROM ADHERENT a
JOIN CATEGORIE_ADHERENT ca
    ON a.id_categorie_adherent = ca.id_categorie_adherent
ORDER BY a.nom_adherent;

-- Q3 : Nombre d'exemplaires par statut
SELECT
    statut_exemplaire,
    COUNT(*) AS nombre_exemplaires
FROM EXEMPLAIRE
GROUP BY statut_exemplaire
ORDER BY statut_exemplaire;

-- Q4 : Emprunts en cours
SELECT
    id_emprunt,
    id_adherent,
    id_exemplaire,
    date_emprunt,
    date_echeance
FROM EMPRUNT
WHERE date_retour IS NULL;

-- Q5 : Œuvres avec leurs auteurs
SELECT
    o.titre,
    a.nom AS nom_auteur,
    a.prenom AS prenom_auteur
FROM OEUVRE o
JOIN OEUVRE_AUTEUR oa
    ON o.id_oeuvre = oa.id_oeuvre
JOIN AUTEUR a
    ON oa.id_auteur = a.id_auteur
ORDER BY o.titre;

-- Q6 : Nombre d'adhérents actifs
SELECT COUNT(*) AS nombre_adherents_actifs
FROM ADHERENT
WHERE statut = 'actif';

-- Q7 : Adhérents sans aucun emprunt
SELECT
    a.id_adherent,
    a.nom_adherent,
    a.prenom_adherent,
    a.email
FROM ADHERENT a
LEFT JOIN EMPRUNT e
    ON a.id_adherent = e.id_adherent
WHERE e.id_emprunt IS NULL;

-- Q8 : Nombre d'exemplaires par agence
SELECT
    ag.nom_agence,
    COUNT(ex.id_exemplaire) AS nombre_exemplaires
FROM AGENCE ag
LEFT JOIN EXEMPLAIRE ex
    ON ag.id_agence = ex.id_agence
GROUP BY ag.id_agence, ag.nom_agence
ORDER BY nombre_exemplaires DESC;

-- Q9 : Détail des emprunts en cours
SELECT
    a.nom_adherent,
    a.prenom_adherent,
    o.titre,
    ex.code_barres,
    ag.nom_agence,
    e.date_echeance
FROM EMPRUNT e
JOIN ADHERENT a
    ON e.id_adherent = a.id_adherent
JOIN EXEMPLAIRE ex
    ON e.id_exemplaire = ex.id_exemplaire
JOIN EDITION ed
    ON ex.id_edition = ed.id_edition
JOIN OEUVRE o
    ON ed.id_oeuvre = o.id_oeuvre
JOIN AGENCE ag
    ON ex.id_agence = ag.id_agence
WHERE e.date_retour IS NULL
ORDER BY e.date_echeance;

-- Q10 : Réservations en attente triées par date et identifiant
SELECT
    r.id_reservation,
    a.nom_adherent,
    a.prenom_adherent,
    o.titre,
    r.date_reservation
FROM RESERVATION r
JOIN ADHERENT a
    ON r.id_adherent = a.id_adherent
JOIN OEUVRE o
    ON r.id_oeuvre = o.id_oeuvre
WHERE r.statut_reservation = 'attente'
ORDER BY r.date_reservation, r.id_reservation;

-- Q11 : Top 5 des œuvres les plus empruntées
SELECT
    o.titre,
    COUNT(e.id_emprunt) AS nombre_emprunts
FROM OEUVRE o
JOIN EDITION ed
    ON o.id_oeuvre = ed.id_oeuvre
JOIN EXEMPLAIRE ex
    ON ed.id_edition = ex.id_edition
JOIN EMPRUNT e
    ON ex.id_exemplaire = e.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
ORDER BY nombre_emprunts DESC
LIMIT 5;

-- Q12 : Œuvres avec leurs catégories
SELECT
    o.titre,
    c.libelle_categorie AS categorie
FROM OEUVRE o
JOIN OEUVRE_CATEGORIE oc
    ON o.id_oeuvre = oc.id_oeuvre
JOIN CATEGORIE_OEUVRE c
    ON oc.id_categorie_oeuvre = c.id_categorie_oeuvre
ORDER BY categorie, o.titre;

-- Q13 : Nombre d'emprunts par catégorie, y compris les catégories à zéro
SELECT
    c.libelle_categorie AS categorie,
    COUNT(e.id_emprunt) AS nombre_emprunts
FROM CATEGORIE_OEUVRE c
LEFT JOIN OEUVRE_CATEGORIE oc
    ON c.id_categorie_oeuvre = oc.id_categorie_oeuvre
LEFT JOIN OEUVRE o
    ON oc.id_oeuvre = o.id_oeuvre
LEFT JOIN EDITION ed
    ON o.id_oeuvre = ed.id_oeuvre
LEFT JOIN EXEMPLAIRE ex
    ON ed.id_edition = ex.id_edition
LEFT JOIN EMPRUNT e
    ON ex.id_exemplaire = e.id_exemplaire
GROUP BY c.id_categorie_oeuvre, c.libelle_categorie
ORDER BY c.libelle_categorie;

-- Q14 : Détail des transferts
SELECT
    ex.code_barres,
    o.titre,
    ags.nom_agence AS agence_source,
    agd.nom_agence AS agence_destination,
    t.statut,
    t.date_demande,
    t.date_expedition,
    t.date_reception
FROM TRANSFERT t
JOIN AGENCE ags
    ON t.id_agence_source = ags.id_agence
JOIN AGENCE agd
    ON t.id_agence_destination = agd.id_agence
JOIN LIGNE_TRANSFERT lt
    ON t.id_transfert = lt.id_transfert
JOIN EXEMPLAIRE ex
    ON lt.id_exemplaire = ex.id_exemplaire
JOIN EDITION ed
    ON ex.id_edition = ed.id_edition
JOIN OEUVRE o
    ON ed.id_oeuvre = o.id_oeuvre
ORDER BY t.date_demande DESC;

-- Q15 : Œuvres jamais empruntées, avec ou sans exemplaires
SELECT
    o.id_oeuvre,
    o.titre,
    COUNT(DISTINCT ex.id_exemplaire) AS nombre_exemplaires
FROM OEUVRE o
LEFT JOIN EDITION ed
    ON o.id_oeuvre = ed.id_oeuvre
LEFT JOIN EXEMPLAIRE ex
    ON ed.id_edition = ex.id_edition
LEFT JOIN EMPRUNT e
    ON ex.id_exemplaire = e.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
HAVING COUNT(e.id_emprunt) = 0
ORDER BY o.titre;
