-- Sélection du schéma
set search_path to pharmaciebd;

-- Insertion des clients
insert into client(nom, prenom, telephone, date_naissance)
values ('Martin', 'Alice', '514-555-0101', '1985-04-12'),
       ('Lefebvre', 'Benoît', '514-555-0102', '1972-09-30'),
       ('Girard', 'Camille', '438-555-0103', '1999-01-22'),
       ('Ouellet', 'David', '450-555-0104', '1960-06-05'),
       ('Fortin', 'Emma', '514-555-0105', '2001-11-18'),
       ('Caron', 'Félix', '438-555-0106', null);

-- Insertion des médecins
insert into medecin(nom, prenom, specialite)
values ('Gagnon', 'Isabelle', 'Médecine familiale'),
       ('Tremblay', 'Marc', 'Cardiologie'),
       ('Roy', 'Sophie', 'Dermatologie'),
       ('Côté', 'Julien', 'Pédiatrie'),
       ('Bouchard', 'Amélie', 'Médecine familiale');

-- Insertion des employés
insert into employe(nom, prenom, poste)
values ('Lavoie', 'Patrick', 'Pharmacien'),
       ('Morin', 'Chloé', 'Technicien'),
       ('Pelletier', 'Hugo', 'Caissier'),
       ('Bélanger', 'Laura', 'Caissier'),
       ('Dubois', 'Nathan', 'Pharmacien');

-- Insertion des fournisseurs
insert into fournisseur(nom, telephone, ville)
values ('PharmaDistri', '514-555-0201', 'Montréal'),
       ('MediSource', '418-555-0202', 'Québec'),
       ('SantéPlus Grossiste', '819-555-0203', 'Sherbrooke'),
       ('NordPharma', '819-555-0204', 'Gatineau'),
       ('BioLab Québec', '418-555-0205', 'Lévis');

-- Insertion des médicaments
insert into medicament(id_fournisseur, nom, prix, quantite_stock, ordonnance_requise)
values (1, 'Acétaminophène 500 mg', 8.99, 120, false),
       (1, 'Ibuprofène 200 mg', 9.49, 85, false),
       (2, 'Amoxicilline 500 mg', 14.75, 40, true),
       (2, 'Atorvastatine 20 mg', 22.30, 25, true),
       (3, 'Crème hydrocortisone 1 %', 11.25, 30, false),
       (3, 'Salbutamol inhalateur', 28.90, 8, true),
       (4, 'Sirop contre la toux', 12.50, 0, false),
       (1, 'Vitamine D 1000 UI', 10.99, 60, false);

-- Insertion des ordonnances
insert into ordonnance(id_client, id_medecin, date_emission)
values (1, 1, '2026-10-02'),
       (2, 2, '2026-10-15'),
       (3, 3, '2026-11-03'),
       (4, 1, '2026-11-20'),
       (2, 2, '2026-12-01'),
       (5, 4, '2026-12-05');

-- Insertion des prescriptions
insert into prescription(id_ordonnance, id_medicament, quantite, posologie)
values (1, 3, 1, '1 comprimé 3 fois par jour pendant 7 jours'),
       (1, 1, 1, '1 comprimé au besoin, maximum 4 par jour'),
       (2, 4, 1, '1 comprimé par jour le soir'),
       (3, 5, 1, 'Appliquer 2 fois par jour'),
       (4, 6, 1, '2 inhalations au besoin'),
       (5, 4, 2, '1 comprimé par jour le soir'),
       (6, 3, 1, '1 comprimé 2 fois par jour pendant 10 jours');

-- Insertion des ventes
insert into vente(id_client, id_employe, date_vente)
values (1, 1, '2026-10-02'),
       (2, 1, '2026-10-15'),
       (3, 2, '2026-11-03'),
       (1, 3, '2026-11-10'),
       (4, 5, '2026-11-20'),
       (2, 3, '2026-12-01'),
       (5, 2, '2026-12-05');

-- Insertion des lignes de vente
insert into ligne_vente(id_vente, id_medicament, quantite)
values (1, 3, 1),
       (1, 1, 2),
       (2, 4, 1),
       (3, 5, 1),
       (3, 2, 1),
       (4, 1, 1),
       (4, 7, 1),
       (5, 6, 1),
       (6, 4, 2),
       (7, 3, 1),
       (7, 2, 2);
