DROP TABLE IF EXISTS `EMPRUNT`;
DROP TABLE IF EXISTS `RESERVATION`;
DROP TABLE IF EXISTS `EMPLOYE`;
DROP TABLE IF EXISTS `ADHERENT`;
DROP TABLE IF EXISTS `EXEMPLAIRE`;
DROP TABLE IF EXISTS `OEUVRE`;
DROP TABLE IF EXISTS `AGENCE`;

CREATE TABLE `AGENCE` (
  `id_agence` INT NOT NULL AUTO_INCREMENT,
  `nom_agence` VARCHAR(255) NOT NULL,
  `adresse` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_agence`)
);

CREATE TABLE `OEUVRE` (
  `id_oeuvre` INT NOT NULL AUTO_INCREMENT,
  `titre` VARCHAR(255) NOT NULL,
  `auteur` VARCHAR(255) NOT NULL,
  `genre` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_oeuvre`)
);

CREATE TABLE `EXEMPLAIRE` (
  `id_exemplaire` INT NOT NULL AUTO_INCREMENT,
  `code_barres` VARCHAR(255) NOT NULL,
  `statut_exemplaire` VARCHAR(255) NOT NULL,
  `id_agence` INT NOT NULL,
  `id_oeuvre` INT NOT NULL,
  PRIMARY KEY (`id_exemplaire`)
);

CREATE TABLE `ADHERENT` (
  `id_adherent` INT NOT NULL AUTO_INCREMENT,
  `nom_adherent` VARCHAR(255) NOT NULL,
  `prenom_adherent` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_adherent`)
);

CREATE TABLE `EMPLOYE` (
  `id_employe` INT NOT NULL AUTO_INCREMENT,
  `nom_employe` VARCHAR(255) NOT NULL,
  `prenom_employe` VARCHAR(255) NOT NULL,
  `fonction` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_employe`)
);

CREATE TABLE `RESERVATION` (
  `id_reservation` INT NOT NULL AUTO_INCREMENT,
  `date_reservation` DATE NOT NULL,
  `statut_reservation` VARCHAR(255) NOT NULL,
  `id_adherent` INT NOT NULL,
  `id_oeuvre` INT NOT NULL,
  PRIMARY KEY (`id_reservation`)
);

CREATE TABLE `EMPRUNT` (
  `id_emprunt` INT NOT NULL AUTO_INCREMENT,
  `date_emprunt` DATE NOT NULL,
  `date_retour` DATE NOT NULL,
  `date_echeance` DATE NOT NULL,
  `id_adherent` INT NOT NULL,
  `id_exemplaire` INT NOT NULL,
  `id_employe` INT NOT NULL,
  PRIMARY KEY (`id_emprunt`)
);

ALTER TABLE `EXEMPLAIRE`
  ADD CONSTRAINT `fk_exemplaire_agence` FOREIGN KEY (`id_agence`) REFERENCES `AGENCE` (`id_agence`);

ALTER TABLE `EXEMPLAIRE`
  ADD CONSTRAINT `fk_exemplaire_oeuvre` FOREIGN KEY (`id_oeuvre`) REFERENCES `OEUVRE` (`id_oeuvre`);

ALTER TABLE `RESERVATION`
  ADD CONSTRAINT `fk_reservation_adherent` FOREIGN KEY (`id_adherent`) REFERENCES `ADHERENT` (`id_adherent`);

ALTER TABLE `RESERVATION`
  ADD CONSTRAINT `fk_reservation_oeuvre` FOREIGN KEY (`id_oeuvre`) REFERENCES `OEUVRE` (`id_oeuvre`);

ALTER TABLE `EMPRUNT`
  ADD CONSTRAINT `fk_emprunt_adherent` FOREIGN KEY (`id_adherent`) REFERENCES `ADHERENT` (`id_adherent`);

ALTER TABLE `EMPRUNT`
  ADD CONSTRAINT `fk_emprunt_exemplaire` FOREIGN KEY (`id_exemplaire`) REFERENCES `EXEMPLAIRE` (`id_exemplaire`);

ALTER TABLE `EMPRUNT`
  ADD CONSTRAINT `fk_emprunt_employe` FOREIGN KEY (`id_employe`) REFERENCES `EMPLOYE` (`id_employe`);