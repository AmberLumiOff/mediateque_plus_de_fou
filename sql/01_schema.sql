
DROP DATABASE IF EXISTS mediatheque_plus;
CREATE DATABASE mediatheque_plus CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mediatheque_plus;

CREATE TABLE AGENCE (
    id_agence INT AUTO_INCREMENT PRIMARY KEY,
    nom_agence VARCHAR(100) NOT NULL,
    adresse VARCHAR(200) NOT NULL,
    ville VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE OEUVRE (
    id_oeuvre INT AUTO_INCREMENT PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    description TEXT,
    langue VARCHAR(50) NOT NULL DEFAULT 'Français'
) ENGINE=InnoDB;

CREATE TABLE EDITION (
    id_edition INT AUTO_INCREMENT PRIMARY KEY,
    id_oeuvre INT NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    editeur VARCHAR(120) NOT NULL,
    date_publication DATE,
    FOREIGN KEY (id_oeuvre) REFERENCES OEUVRE(id_oeuvre)
) ENGINE=InnoDB;

CREATE TABLE EXEMPLAIRE (
    id_exemplaire INT AUTO_INCREMENT PRIMARY KEY,
    id_edition INT NOT NULL,
    id_agence INT NOT NULL,
    code_barres VARCHAR(40) NOT NULL UNIQUE,
    statut_exemplaire ENUM('disponible','emprunte','maintenance','transfert') NOT NULL DEFAULT 'disponible',
    date_acquisition DATE NOT NULL,
    FOREIGN KEY (id_edition) REFERENCES EDITION(id_edition),
    FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence),
    INDEX idx_exemplaire_agence_statut (id_agence, statut_exemplaire)
) ENGINE=InnoDB;

CREATE TABLE AUTEUR (
    id_auteur INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE CATEGORIE_OEUVRE (
    id_categorie_oeuvre INT AUTO_INCREMENT PRIMARY KEY,
    libelle_categorie VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE OEUVRE_AUTEUR (
    id_oeuvre INT NOT NULL,
    id_auteur INT NOT NULL,
    PRIMARY KEY (id_oeuvre,id_auteur),
    FOREIGN KEY (id_oeuvre) REFERENCES OEUVRE(id_oeuvre),
    FOREIGN KEY (id_auteur) REFERENCES AUTEUR(id_auteur)
) ENGINE=InnoDB;

CREATE TABLE OEUVRE_CATEGORIE (
    id_oeuvre INT NOT NULL,
    id_categorie_oeuvre INT NOT NULL,
    PRIMARY KEY (id_oeuvre,id_categorie_oeuvre),
    FOREIGN KEY (id_oeuvre) REFERENCES OEUVRE(id_oeuvre),
    FOREIGN KEY (id_categorie_oeuvre) REFERENCES CATEGORIE_OEUVRE(id_categorie_oeuvre)
) ENGINE=InnoDB;

CREATE TABLE CATEGORIE_ADHERENT (
    id_categorie_adherent INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(80) NOT NULL UNIQUE,
    quota_emprunts INT NOT NULL CHECK (quota_emprunts > 0),
    duree_pret INT NOT NULL CHECK (duree_pret > 0),
    max_renouvellements INT NOT NULL DEFAULT 0 CHECK (max_renouvellements >= 0)
) ENGINE=InnoDB;

CREATE TABLE ADHERENT (
    id_adherent INT AUTO_INCREMENT PRIMARY KEY,
    id_categorie_adherent INT NOT NULL,
    nom_adherent VARCHAR(100) NOT NULL,
    prenom_adherent VARCHAR(100) NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    statut ENUM('actif','suspendu','inactif') NOT NULL DEFAULT 'actif',
    date_inscription DATE NOT NULL,
    FOREIGN KEY (id_categorie_adherent) REFERENCES CATEGORIE_ADHERENT(id_categorie_adherent)
) ENGINE=InnoDB;

CREATE TABLE EMPLOYE (
    id_employe INT AUTO_INCREMENT PRIMARY KEY,
    id_agence INT NOT NULL,
    nom_employe VARCHAR(100) NOT NULL,
    prenom_employe VARCHAR(100) NOT NULL,
    fonction ENUM('agent','responsable','administrateur') NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence)
) ENGINE=InnoDB;

CREATE TABLE EMPRUNT (
    id_emprunt INT AUTO_INCREMENT PRIMARY KEY,
    id_adherent INT NOT NULL,
    id_exemplaire INT NOT NULL,
    id_employe INT NOT NULL,
    date_emprunt DATE NOT NULL,
    date_echeance DATE NOT NULL,
    date_retour DATE DEFAULT NULL,
    nombre_renouvellements INT NOT NULL DEFAULT 0,
    active_exemplaire_id INT GENERATED ALWAYS AS
        (CASE WHEN date_retour IS NULL THEN id_exemplaire ELSE NULL END) STORED,
    CHECK (date_echeance >= date_emprunt),
    CHECK (date_retour IS NULL OR date_retour >= date_emprunt),
    CHECK (nombre_renouvellements >= 0),
    FOREIGN KEY (id_adherent) REFERENCES ADHERENT(id_adherent),
    FOREIGN KEY (id_exemplaire) REFERENCES EXEMPLAIRE(id_exemplaire),
    FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe),
    INDEX idx_emprunt_adherent (id_adherent),
    INDEX idx_emprunt_dates (date_emprunt,date_echeance,date_retour),
    UNIQUE KEY uq_un_seul_pret_actif (active_exemplaire_id)
) ENGINE=InnoDB;

CREATE TABLE RESERVATION (
    id_reservation INT AUTO_INCREMENT PRIMARY KEY,
    id_adherent INT NOT NULL,
    id_oeuvre INT NOT NULL,
    date_reservation DATETIME NOT NULL,
    statut_reservation ENUM('attente','attribuee','annulee','expiree') NOT NULL DEFAULT 'attente',
    date_expiration DATE DEFAULT NULL,
    FOREIGN KEY (id_adherent) REFERENCES ADHERENT(id_adherent),
    FOREIGN KEY (id_oeuvre) REFERENCES OEUVRE(id_oeuvre),
    INDEX idx_reservation_file (id_oeuvre,statut_reservation,date_reservation,id_reservation)
) ENGINE=InnoDB;

CREATE TABLE PENALITE (
    id_penalite INT AUTO_INCREMENT PRIMARY KEY,
    id_emprunt INT NOT NULL UNIQUE,
    montant DECIMAL(8,2) NOT NULL CHECK (montant >= 0),
    date_creation DATE NOT NULL,
    statut_paiement ENUM('a_payer','payee','annulee') NOT NULL DEFAULT 'a_payer',
    date_paiement DATE DEFAULT NULL,
    FOREIGN KEY (id_emprunt) REFERENCES EMPRUNT(id_emprunt)
) ENGINE=InnoDB;

CREATE TABLE TRANSFERT (
    id_transfert INT AUTO_INCREMENT PRIMARY KEY,
    id_agence_source INT NOT NULL,
    id_agence_destination INT NOT NULL,
    date_demande DATE NOT NULL,
    date_expedition DATE DEFAULT NULL,
    date_reception DATE DEFAULT NULL,
    statut ENUM('demande','en_cours','termine','annule') NOT NULL DEFAULT 'demande',
    CHECK (id_agence_source <> id_agence_destination),
    FOREIGN KEY (id_agence_source) REFERENCES AGENCE(id_agence),
    FOREIGN KEY (id_agence_destination) REFERENCES AGENCE(id_agence)
) ENGINE=InnoDB;

CREATE TABLE LIGNE_TRANSFERT (
    id_ligne_transfert INT AUTO_INCREMENT PRIMARY KEY,
    id_transfert INT NOT NULL,
    id_exemplaire INT NOT NULL,
    date_ajout DATE NOT NULL,
    FOREIGN KEY (id_transfert) REFERENCES TRANSFERT(id_transfert),
    FOREIGN KEY (id_exemplaire) REFERENCES EXEMPLAIRE(id_exemplaire),
    UNIQUE KEY uq_transfert_exemplaire (id_transfert,id_exemplaire)
) ENGINE=InnoDB;
