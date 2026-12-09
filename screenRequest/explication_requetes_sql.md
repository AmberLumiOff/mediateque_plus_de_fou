# Médiathèque+ : explication des 15 requêtes SQL

## Les notions clés

- **`JOIN` (= `INNER JOIN`)** : ne garde que les lignes qui ont une correspondance des deux côtés. Idéal quand on veut seulement ce qui « existe ».
- **`LEFT JOIN`** : garde **toutes** les lignes de la table de gauche, même sans correspondance (les colonnes de droite valent alors `NULL`). Indispensable pour « y compris à 0 » ou « jamais ».
- **`GROUP BY` + `COUNT`** : regroupe les lignes puis compte par groupe.
- **`COUNT(*)` vs `COUNT(colonne)`** : `COUNT(*)` compte toutes les lignes ; `COUNT(colonne)` ignore les `NULL`. C'est le cœur des Q8, Q13 et Q15.
- **`IS NULL`** : on ne peut pas écrire `= NULL`, il faut `IS NULL`.
- **Alias (`a`, `o`, `ex`…)** : raccourcissent l'écriture et sont obligatoires quand une même table apparaît deux fois (Q14).

---

## Q1 : adhérents triés par nom puis prénom

```sql
SELECT nom_adherent, prenom_adherent, email
FROM ADHERENT
ORDER BY nom_adherent, prenom_adherent;
```

- `SELECT` : les 3 colonnes demandées.
- `FROM ADHERENT` : une seule table, pas de jointure.
- `ORDER BY` à deux colonnes : tri sur le nom, le prénom départage les homonymes.

## Q2 : adhérent + catégorie, quota, durée de prêt

```sql
SELECT a.nom_adherent, a.prenom_adherent,
       ca.libelle, ca.quota_emprunts, ca.duree_pret
FROM ADHERENT a
JOIN CATEGORIE_ADHERENT ca
    ON a.id_categorie_adherent = ca.id_categorie_adherent
ORDER BY a.nom_adherent;
```

- Les infos de catégorie sont dans une autre table (normalisation) : on joint via la clé étrangère.
- `JOIN` simple : chaque adhérent a une catégorie.
- Les préfixes `a.` / `ca.` précisent de quelle table vient chaque colonne.

## Q3 : nombre d'exemplaires par statut

```sql
SELECT statut_exemplaire, COUNT(*) AS nombre_exemplaires
FROM EXEMPLAIRE
GROUP BY statut_exemplaire
ORDER BY statut_exemplaire;
```

- « Pour chaque… » = `GROUP BY`.
- Toute colonne non agrégée du `SELECT` doit figurer dans le `GROUP BY`.
- `AS` donne un nom lisible à la colonne calculée.

## Q4 : emprunts en cours

```sql
SELECT id_emprunt, id_adherent, id_exemplaire, date_emprunt, date_echeance
FROM EMPRUNT
WHERE date_retour IS NULL;
```

- Un emprunt « en cours » est modélisé par l'absence de date de retour.
- `IS NULL`, jamais `= NULL` (qui ne renvoie rien).

## Q5 : œuvres avec leurs auteurs

```sql
SELECT o.titre, a.nom AS nom_auteur, a.prenom AS prenom_auteur
FROM OEUVRE o
JOIN OEUVRE_AUTEUR oa ON o.id_oeuvre = oa.id_oeuvre
JOIN AUTEUR a         ON oa.id_auteur = a.id_auteur
ORDER BY o.titre;
```

- Relation **plusieurs-à-plusieurs** : passage par la **table d'association** `OEUVRE_AUTEUR`.
- Chaîne de jointures : œuvre → association → auteur.
- Une œuvre à 2 auteurs apparaît sur 2 lignes (ce que veut l'énoncé).
- Les alias `AS nom_auteur` évitent la confusion entre colonnes.

## Q6 : nombre d'adhérents actifs

```sql
SELECT COUNT(*) AS nombre_adherents_actifs
FROM ADHERENT
WHERE statut = 'actif';
```

- `WHERE` filtre **avant** le comptage.
- Pas de `GROUP BY` : on veut un seul chiffre global.

## Q7 : adhérents sans aucun emprunt

```sql
SELECT a.id_adherent, a.nom_adherent, a.prenom_adherent, a.email
FROM ADHERENT a
LEFT JOIN EMPRUNT e ON a.id_adherent = e.id_adherent
WHERE e.id_emprunt IS NULL;
```

- Schéma classique de l'**anti-jointure**.
- Le `LEFT JOIN` garde tous les adhérents ; ceux sans emprunt ont `NULL` côté `EMPRUNT`.
- `WHERE ... IS NULL` isole justement ceux-là. Un `INNER JOIN` ferait l'inverse.

## Q8 : exemplaires par agence, du plus grand au plus petit

```sql
SELECT ag.nom_agence, COUNT(ex.id_exemplaire) AS nombre_exemplaires
FROM AGENCE ag
LEFT JOIN EXEMPLAIRE ex ON ag.id_agence = ex.id_agence
GROUP BY ag.id_agence, ag.nom_agence
ORDER BY nombre_exemplaires DESC;
```

- `LEFT JOIN` : une agence sans exemplaire doit quand même apparaître (avec 0).
- `COUNT(ex.id_exemplaire)` et **pas** `COUNT(*)` : avec un `LEFT JOIN`, une agence vide donne 1 ligne pleine de `NULL`, donc `COUNT(*)` afficherait 1 au lieu de 0.
- `GROUP BY` sur l'id **et** le nom : l'id garantit l'unicité (deux agences pourraient avoir le même nom), le nom est requis car il est dans le `SELECT`.
- `DESC` : décroissant.

## Q9 : détail des emprunts en cours

```sql
SELECT a.nom_adherent, a.prenom_adherent, o.titre,
       ex.code_barres, ag.nom_agence, e.date_echeance
FROM EMPRUNT e
JOIN ADHERENT a    ON e.id_adherent = a.id_adherent
JOIN EXEMPLAIRE ex ON e.id_exemplaire = ex.id_exemplaire
JOIN EDITION ed    ON ex.id_edition = ed.id_edition
JOIN OEUVRE o      ON ed.id_oeuvre = o.id_oeuvre
JOIN AGENCE ag     ON ex.id_agence = ag.id_agence
WHERE e.date_retour IS NULL
ORDER BY e.date_echeance;
```

- Les infos sont réparties sur 6 tables.
- Chemin vers le titre : **emprunt → exemplaire → édition → œuvre** (un exemplaire est la copie physique d'une *édition*, qui appartient à une *œuvre*).
- L'agence vient de l'exemplaire (« agence de l'exemplaire »).
- On part de `EMPRUNT` car c'est le sujet de la requête.
- `WHERE` = en cours (cf. Q4), `ORDER BY` = tri par échéance.

## Q10 : réservations en attente

```sql
SELECT r.id_reservation, a.nom_adherent, a.prenom_adherent,
       o.titre, r.date_reservation
FROM RESERVATION r
JOIN ADHERENT a ON r.id_adherent = a.id_adherent
JOIN OEUVRE o   ON r.id_oeuvre = o.id_oeuvre
WHERE r.statut_reservation = 'attente'
ORDER BY r.date_reservation, r.id_reservation;
```

- On filtre le statut, puis on trie de la plus ancienne à la plus récente (`ASC` par défaut).
- Le **second critère** `id_reservation` départage les égalités de date/heure, comme demandé (file d'attente : premier arrivé, premier servi).

## Q11 : top 5 des œuvres les plus empruntées

```sql
SELECT o.titre, COUNT(e.id_emprunt) AS nombre_emprunts
FROM OEUVRE o
JOIN EDITION ed    ON o.id_oeuvre = ed.id_oeuvre
JOIN EXEMPLAIRE ex ON ed.id_edition = ex.id_edition
JOIN EMPRUNT e     ON ex.id_exemplaire = e.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
ORDER BY nombre_emprunts DESC
LIMIT 5;
```

- « Toutes éditions confondues » : on remonte à l'**œuvre** et on groupe dessus (pas sur l'édition).
- `JOIN` simple : une œuvre jamais empruntée n'a rien à faire dans un top.
- `ORDER BY ... DESC` puis `LIMIT 5` garde les 5 premières (selon le SGBD : `LIMIT`, `TOP 5` ou `FETCH FIRST 5 ROWS ONLY`).
- Piège : en cas d'égalité au 5e rang, `LIMIT` coupe arbitrairement.

## Q12 : œuvres avec leurs catégories

```sql
SELECT o.titre, c.libelle_categorie AS categorie
FROM OEUVRE o
JOIN OEUVRE_CATEGORIE oc ON o.id_oeuvre = oc.id_oeuvre
JOIN CATEGORIE_OEUVRE c  ON oc.id_categorie_oeuvre = c.id_categorie_oeuvre
ORDER BY categorie, o.titre;
```

- Même logique que Q5 (plusieurs-à-plusieurs, table d'association).
- Tri par catégorie **puis** par titre.
- L'alias `categorie` est utilisable dans `ORDER BY` (autorisé, contrairement au `WHERE`).

## Q13 : emprunts par catégorie, y compris 0

```sql
SELECT c.libelle_categorie AS categorie,
       COUNT(e.id_emprunt) AS nombre_emprunts
FROM CATEGORIE_OEUVRE c
LEFT JOIN OEUVRE_CATEGORIE oc ON c.id_categorie_oeuvre = oc.id_categorie_oeuvre
LEFT JOIN OEUVRE o            ON oc.id_oeuvre = o.id_oeuvre
LEFT JOIN EDITION ed          ON o.id_oeuvre = ed.id_oeuvre
LEFT JOIN EXEMPLAIRE ex       ON ed.id_edition = ex.id_edition
LEFT JOIN EMPRUNT e           ON ex.id_exemplaire = e.id_exemplaire
GROUP BY c.id_categorie_oeuvre, c.libelle_categorie
ORDER BY c.libelle_categorie;
```

- On **part de `CATEGORIE_OEUVRE`** (la table dont on veut toutes les lignes) puis on enchaîne des `LEFT JOIN` : si un maillon manque (catégorie sans œuvre, œuvre sans exemplaire, exemplaire jamais emprunté), la catégorie reste, avec 0.
- **Tous** les joins doivent être des `LEFT JOIN` : un seul `INNER JOIN` au milieu supprimerait les catégories à 0.
- `COUNT(e.id_emprunt)` ignore les `NULL` → donne bien 0.
- « Un emprunt compte dans chacune des catégories de l'œuvre » : automatique, car une œuvre à 2 catégories génère une ligne par catégorie.

## Q14 : détail des transferts

```sql
SELECT ex.code_barres, o.titre,
       ags.nom_agence AS agence_source,
       agd.nom_agence AS agence_destination,
       t.statut, t.date_demande, t.date_expedition, t.date_reception
FROM TRANSFERT t
JOIN AGENCE ags         ON t.id_agence_source = ags.id_agence
JOIN AGENCE agd         ON t.id_agence_destination = agd.id_agence
JOIN LIGNE_TRANSFERT lt ON t.id_transfert = lt.id_transfert
JOIN EXEMPLAIRE ex      ON lt.id_exemplaire = ex.id_exemplaire
JOIN EDITION ed         ON ex.id_edition = ed.id_edition
JOIN OEUVRE o           ON ed.id_oeuvre = o.id_oeuvre
ORDER BY t.date_demande DESC;
```

- **`AGENCE` jointe deux fois** : un transfert a une agence source *et* une destination, deux clés étrangères vers la même table. Il faut deux **alias différents** (`ags`, `agd`).
- `LIGNE_TRANSFERT` est la table d'association entre un transfert et les exemplaires qu'il contient.
- Le reste est la chaîne habituelle exemplaire → édition → œuvre pour le titre.
- `DESC` : transferts les plus récents en premier.

## Q15 : œuvres jamais empruntées

```sql
SELECT o.id_oeuvre, o.titre,
       COUNT(DISTINCT ex.id_exemplaire) AS nombre_exemplaires
FROM OEUVRE o
LEFT JOIN EDITION ed    ON o.id_oeuvre = ed.id_oeuvre
LEFT JOIN EXEMPLAIRE ex ON ed.id_edition = ex.id_edition
LEFT JOIN EMPRUNT e     ON ex.id_exemplaire = e.id_exemplaire
GROUP BY o.id_oeuvre, o.titre
HAVING COUNT(e.id_emprunt) = 0
ORDER BY o.titre;
```

- `LEFT JOIN` partout : l'énoncé veut aussi les œuvres **sans exemplaire**.
- `HAVING COUNT(e.id_emprunt) = 0` : filtre **après** regroupement, sur un résultat agrégé (`WHERE` ne peut pas).
- Cela couvre le piège de l'énoncé : une œuvre à plusieurs exemplaires dont **un seul** a été emprunté a un compte ≥ 1, donc elle est exclue. Un simple `WHERE e.id_emprunt IS NULL` la ferait apparaître à tort via ses autres exemplaires.
- `COUNT(DISTINCT ex.id_exemplaire)` : évite de compter un exemplaire plusieurs fois si les lignes se multiplient (protection).

---

## Récap pour l'oral

| Situation dans l'énoncé | Outil |
|---|---|
| « y compris à 0 », « sans… », « jamais… » | `LEFT JOIN` |
| compter par groupe (« pour chaque… ») | `GROUP BY` + `COUNT` |
| compter avec un `LEFT JOIN` | `COUNT(colonne)`, pas `COUNT(*)` |
| filtrer sur une ligne | `WHERE` |
| filtrer sur un résultat agrégé | `HAVING` |
| plusieurs-à-plusieurs | table d'association (Q5, Q12, Q13, Q14) |
| même table utilisée deux fois | deux alias (Q14) |
| « en cours » | `date_retour IS NULL` |
