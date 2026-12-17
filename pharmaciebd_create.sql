-- Schéma
drop schema if exists pharmaciebd cascade;
create schema pharmaciebd;
set search_path to pharmaciebd;

-- Clients
create table client
(
    id_client      integer generated always as identity primary key,
    nom            varchar(100) not null,
    prenom         varchar(100) not null,
    telephone      varchar(20)  not null unique,
    date_naissance date
);

-- Médecins
create table medecin
(
    id_medecin integer generated always as identity primary key,
    nom        varchar(100) not null,
    prenom     varchar(100) not null,
    specialite varchar(100) not null
);

-- Employés
create table employe
(
    id_employe integer generated always as identity primary key,
    nom        varchar(100) not null,
    prenom     varchar(100) not null,
    poste      varchar(50)  not null check (poste in ('Pharmacien', 'Technicien', 'Caissier'))
);

-- Fournisseurs
create table fournisseur
(
    id_fournisseur integer generated always as identity primary key,
    nom            varchar(100) not null unique,
    telephone      varchar(20)  not null,
    ville          varchar(100) not null
);

-- Médicaments
create table medicament
(
    id_medicament      integer generated always as identity primary key,
    id_fournisseur     integer references fournisseur (id_fournisseur) not null,
    nom                varchar(100)                                    not null unique,
    prix               numeric(8, 2)                                   not null check (prix >= 0),
    quantite_stock     integer                                         not null check (quantite_stock >= 0),
    ordonnance_requise boolean                                         not null
);

-- Ordonnances
create table ordonnance
(
    id_ordonnance integer generated always as identity primary key,
    id_client     integer references client (id_client)   not null,
    id_medecin    integer references medecin (id_medecin) not null,
    date_emission date                                    not null
);

-- Ventes
create table vente
(
    id_vente   integer generated always as identity primary key,
    id_client  integer references client (id_client)   not null,
    id_employe integer references employe (id_employe) not null,
    date_vente date                                    not null
);

-- Prescriptions
create table prescription
(
    id_ordonnance integer references ordonnance (id_ordonnance) on delete cascade,
    id_medicament integer references medicament (id_medicament),
    quantite      integer      not null check (quantite > 0),
    posologie     varchar(200) not null,
    primary key (id_ordonnance, id_medicament)
);

-- Lignes de vente
create table ligne_vente
(
    id_vente      integer references vente (id_vente) on delete cascade,
    id_medicament integer references medicament (id_medicament),
    quantite      integer not null check (quantite > 0),
    primary key (id_vente, id_medicament)
);
