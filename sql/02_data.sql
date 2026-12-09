USE mediatheque_plus;

INSERT INTO AGENCE (nom_agence, adresse, ville) VALUES
('Médiathèque Centre', '10 rue de la République', 'Castres'),
('Médiathèque Nord', '4 avenue des Écoles', 'Mazamet'),
('Médiathèque Sud', '22 boulevard des Jardins', 'Labruguière');

INSERT INTO OEUVRE (titre, description, langue) VALUES
('Le Petit Prince', 'Conte philosophique', 'Français'),
('Les Misérables', 'Roman de Victor Hugo', 'Français'),
('Vingt mille lieues sous les mers', 'Roman d aventure', 'Français'),
('L Étranger', 'Roman', 'Français'),
('La planète des livres', 'Œuvre de test sans emprunt', 'Français');

INSERT INTO EDITION (id_oeuvre, isbn, editeur, date_publication) VALUES
(1, '9782070612758', 'Gallimard', '2007-01-01'),
(2, '9782253096344', 'Le Livre de Poche', '2018-01-01'),
(3, '9782070416760', 'Folio', '2005-01-01'),
(4, '9782070360024', 'Gallimard', '1972-01-01'),
(5, '9782000000005', 'Éditions Démo', '2024-01-01');

INSERT INTO EXEMPLAIRE (id_edition, id_agence, code_barres, statut_exemplaire, date_acquisition) VALUES
(1, 1, 'MED-0001', 'emprunte', '2023-02-01'),
(2, 1, 'MED-0002', 'emprunte', '2023-03-01'),
(3, 2, 'MED-0003', 'disponible', '2024-01-10'),
(4, 2, 'MED-0004', 'emprunte', '2024-02-10'),
(1, 3, 'MED-0005', 'disponible', '2024-03-10'),
(2, 3, 'MED-0006', 'disponible', '2024-04-10'),
(3, 1, 'MED-0007', 'maintenance', '2024-05-10'),
(5, 2, 'MED-0008', 'disponible', '2025-01-10');

INSERT INTO AUTEUR (nom, prenom) VALUES
('Saint-Exupéry', 'Antoine de'),
('Hugo', 'Victor'),
('Verne', 'Jules'),
('Camus', 'Albert');

INSERT INTO GENRE (libelle_genre) VALUES
('Roman'),
('Conte'),
('Aventure');

INSERT INTO OEUVRE_AUTEUR VALUES
(1,1),(2,2),(3,3),(4,4),(5,1);

INSERT INTO OEUVRE_GENRE VALUES
(1,2),(2,1),(3,3),(4,1),(5,2);

INSERT INTO CATEGORIE (libelle, quota_emprunts, duree_pret, max_renouvellements) VALUES
('Adulte', 5, 21, 2),
('Jeune', 3, 14, 1),
('Étudiant', 6, 28, 2);

INSERT INTO ADHERENT (id_categorie, nom_adherent, prenom_adherent, email, statut, date_inscription) VALUES
(1, 'Martin', 'Alice', 'alice.martin@example.test', 'actif', '2024-01-15'),
(1, 'Durand', 'Lucas', 'lucas.durand@example.test', 'actif', '2024-02-10'),
(2, 'Petit', 'Emma', 'emma.petit@example.test', 'actif', '2024-03-12'),
(3, 'Bernard', 'Hugo', 'hugo.bernard@example.test', 'actif', '2024-04-20'),
(2, 'Robert', 'Lina', 'lina.robert@example.test', 'suspendu', '2024-05-01');

INSERT INTO EMPLOYE (id_agence, nom_employe, prenom_employe, fonction, email) VALUES
(1, 'Moreau', 'Sophie', 'agent', 'sophie.moreau@example.test'),
(2, 'Garcia', 'Nicolas', 'agent', 'nicolas.garcia@example.test'),
(3, 'Lopez', 'Julie', 'responsable', 'julie.lopez@example.test');

INSERT INTO EMPRUNT
(id_adherent, id_exemplaire, id_employe, date_emprunt, date_echeance, date_retour, nombre_renouvellements)
VALUES
(1, 1, 1, '2026-11-20', '2026-12-11', NULL, 0),
(2, 2, 1, '2026-10-20', '2026-11-10', NULL, 0),
(3, 4, 2, '2026-11-15', '2026-11-29', NULL, 0),
(1, 3, 2, '2026-09-01', '2026-09-22', '2026-09-25', 0),
(2, 5, 3, '2026-08-03', '2026-08-24', '2026-08-24', 0),
(3, 6, 3, '2026-07-05', '2026-07-19', '2026-07-25', 0),
(4, 3, 2, '2026-06-01', '2026-06-29', '2026-07-04', 1),
(1, 4, 1, '2026-05-01', '2026-05-22', '2026-05-21', 0),
(2, 6, 3, '2026-04-02', '2026-04-23', '2026-04-23', 0),
(4, 5, 3, '2026-03-02', '2026-03-30', '2026-04-02', 0);

INSERT INTO RESERVATION (id_adherent, id_oeuvre, date_reservation, statut_reservation, date_expiration) VALUES
(4, 1, '2026-12-01 09:00:00', 'attente', NULL),
(3, 1, '2026-12-01 10:00:00', 'attente', NULL),
(2, 5, '2026-11-20 11:00:00', 'annulee', NULL),
(1, 2, '2026-11-25 12:00:00', 'attente', NULL);

INSERT INTO PENALITE (id_emprunt, montant, date_creation, statut_paiement) VALUES
(6, 3.00, '2026-07-25', 'a_payer'),
(7, 2.50, '2026-07-04', 'payee'),
(10, 1.50, '2026-04-02', 'a_payer');

INSERT INTO TRANSFERT (id_agence_source, id_agence_destination, date_demande, date_expedition, statut) VALUES
(1, 2, '2026-11-28', '2026-11-29', 'en_cours');

INSERT INTO LIGNE_TRANSFERT (id_transfert, id_exemplaire, date_ajout) VALUES
(1, 7, '2026-11-28');
