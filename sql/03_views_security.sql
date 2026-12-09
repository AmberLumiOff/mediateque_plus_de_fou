USE mediatheque_plus;

CREATE OR REPLACE VIEW vue_analyste_agence AS
SELECT
    a.id_agence,
    a.nom_agence,
    COUNT(DISTINCT ex.id_exemplaire) AS nombre_exemplaires,
    COUNT(DISTINCT CASE WHEN ex.statut_exemplaire = 'disponible' THEN ex.id_exemplaire END) AS exemplaires_disponibles,
    COUNT(DISTINCT CASE WHEN ex.statut_exemplaire = 'maintenance' THEN ex.id_exemplaire END) AS exemplaires_maintenance,
    COUNT(DISTINCT CASE WHEN ex.statut_exemplaire = 'emprunte' THEN ex.id_exemplaire END) AS exemplaires_empruntes,
    COUNT(DISTINCT CASE WHEN emp.id_emprunt IS NOT NULL THEN emp.id_emprunt END) AS nombre_emprunts
FROM AGENCE a
LEFT JOIN EXEMPLAIRE ex ON ex.id_agence = a.id_agence
LEFT JOIN EMPLOYE e ON e.id_agence = a.id_agence
LEFT JOIN EMPRUNT emp ON emp.id_employe = e.id_employe
GROUP BY a.id_agence, a.nom_agence;

CREATE ROLE IF NOT EXISTS 'role_admin_technique';
CREATE ROLE IF NOT EXISTS 'role_responsable_agence';
CREATE ROLE IF NOT EXISTS 'role_agent_pret';
CREATE ROLE IF NOT EXISTS 'role_analyste';

GRANT ALL PRIVILEGES ON mediatheque_plus.* TO 'role_admin_technique';

GRANT SELECT, INSERT, UPDATE ON mediatheque_plus.* TO 'role_responsable_agence';

GRANT SELECT ON mediatheque_plus.* TO 'role_agent_pret';
GRANT INSERT, UPDATE ON mediatheque_plus.EMPRUNT TO 'role_agent_pret';
GRANT INSERT, UPDATE ON mediatheque_plus.RESERVATION TO 'role_agent_pret';
GRANT UPDATE ON mediatheque_plus.EXEMPLAIRE TO 'role_agent_pret';
GRANT INSERT, UPDATE ON mediatheque_plus.PENALITE TO 'role_agent_pret';

GRANT SELECT ON mediatheque_plus.vue_analyste_agence TO 'role_analyste';

CREATE USER IF NOT EXISTS 'med_admin'@'localhost' IDENTIFIED BY 'ChangeThis_Admin_123!';
CREATE USER IF NOT EXISTS 'med_responsable'@'localhost' IDENTIFIED BY 'ChangeThis_Responsable_123!';
CREATE USER IF NOT EXISTS 'med_agent'@'localhost' IDENTIFIED BY 'ChangeThis_Agent_123!';
CREATE USER IF NOT EXISTS 'med_analyste'@'localhost' IDENTIFIED BY 'ChangeThis_Analyste_123!';

GRANT 'role_admin_technique' TO 'med_admin'@'localhost';
GRANT 'role_responsable_agence' TO 'med_responsable'@'localhost';
GRANT 'role_agent_pret' TO 'med_agent'@'localhost';
GRANT 'role_analyste' TO 'med_analyste'@'localhost';

SET DEFAULT ROLE role_admin_technique FOR 'med_admin'@'localhost';
SET DEFAULT ROLE role_responsable_agence FOR 'med_responsable'@'localhost';
SET DEFAULT ROLE 'role_agent_pret' TO 'med_agent'@'localhost';
SET DEFAULT ROLE 'role_analyste' TO 'med_analyste'@'localhost';

REVOKE INSERT, UPDATE, DELETE ON mediatheque_plus.* FROM 'role_analyste';
