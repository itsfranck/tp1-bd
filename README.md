# PharmacieBD

## Description générale

### Contexte

Une pharmacie de quartier doit suivre beaucoup d'informations chaque jour : les clients qui viennent chercher des
médicaments, les ordonnances écrites par les médecins, les médicaments en stock, les fournisseurs qui les livrent et
les ventes faites au comptoir par les employés. Quand ces informations sont gardées sur papier ou dans des fichiers
séparés, il devient difficile de savoir rapidement quel médicament manque, quel client a quelle ordonnance ou combien
la pharmacie a vendu dans une journée.

PharmacieBD est une base de données relationnelle (PostgreSQL) qui regroupe toutes ces informations au même endroit.

### Objectifs

- Garder une liste à jour des clients, des médecins, des employés et des fournisseurs.
- Gérer le catalogue des médicaments, avec leur prix, la quantité en stock et s'ils demandent une ordonnance.
- Enregistrer les ordonnances : quel médecin l'a écrite, pour quel client, quels médicaments, en quelle quantité et
  avec quelle posologie.
- Enregistrer les ventes : quel employé a fait la vente, à quel client, quels médicaments et en quelle quantité.
- Permettre de sortir des statistiques simples : médicaments les plus vendus, ventes par employé, stock faible, etc.

### Principales fonctionnalités

1. **Gestion des clients** : ajouter un client avec son nom, son téléphone et sa date de naissance, puis retrouver
   ses ordonnances et ses achats.
2. **Gestion des médicaments et du stock** : chaque médicament a un prix, une quantité en stock et un indicateur
   qui dit s'il faut une ordonnance pour l'acheter.
3. **Gestion des fournisseurs** : chaque médicament vient d'un fournisseur, ce qui permet de savoir qui contacter
   quand le stock est bas.
4. **Ordonnances** : un médecin rédige une ordonnance pour un client. Une ordonnance peut contenir plusieurs
   médicaments, chacun avec une quantité et une posologie (par exemple « 1 comprimé 2 fois par jour »).
5. **Ventes** : un employé enregistre une vente pour un client. Une vente peut contenir plusieurs médicaments, chacun
   avec la quantité vendue.
6. **Rapports** : grâce aux requêtes SQL, on peut calculer le total des ventes, classer les médicaments les plus
   vendus ou trouver les clients qui n'ont jamais acheté.

### Fonctionnement : entités et associations

La base contient 7 entités :

| Entité | Rôle |
|---|---|
| Client | Personne qui achète des médicaments ou qui reçoit une ordonnance |
| Medecin | Médecin qui rédige les ordonnances |
| Employe | Employé de la pharmacie qui enregistre les ventes |
| Fournisseur | Entreprise qui fournit les médicaments |
| Medicament | Produit vendu par la pharmacie |
| Ordonnance | Prescription écrite par un médecin pour un client |
| Vente | Achat fait par un client au comptoir |

Les associations entre ces entités sont les suivantes :

- Un **client** peut avoir plusieurs **ordonnances**, mais une ordonnance appartient à un seul client.
- Un **médecin** peut rédiger plusieurs **ordonnances**, mais une ordonnance est rédigée par un seul médecin.
- Un **fournisseur** peut fournir plusieurs **médicaments**, mais un médicament vient d'un seul fournisseur.
- Un **client** peut faire plusieurs **ventes**, et chaque vente est faite par un seul client.
- Un **employé** peut enregistrer plusieurs **ventes**, et chaque vente est enregistrée par un seul employé.
- Une **ordonnance** contient un ou plusieurs **médicaments**, et un médicament peut être prescrit dans plusieurs
  ordonnances. C'est une association plusieurs-à-plusieurs (**Prescription**), avec la quantité et la posologie.
- Une **vente** contient un ou plusieurs **médicaments**, et un médicament peut être vendu dans plusieurs ventes.
  C'est aussi une association plusieurs-à-plusieurs (**LigneVente**), avec la quantité vendue.

Par exemple, quand un client arrive avec une ordonnance, l'employé retrouve l'ordonnance, vérifie les médicaments
prescrits, puis crée une vente avec ces médicaments. Le stock de chaque médicament vendu peut ensuite être mis à jour.

## Modèle logique

![Modèle logique](pharmaciebd_logique.png)

```plantuml
@startuml
skinparam classIconStyle true
hide empty methods
hide empty fields

entity Client {
    *id_client : INT
    --
    *nom : VARCHAR
    *prenom : VARCHAR
    *telephone : VARCHAR
    date_naissance : DATE
}

entity Medecin {
    *id_medecin : INT
    --
    *nom : VARCHAR
    *prenom : VARCHAR
    *specialite : VARCHAR
}

entity Employe {
    *id_employe : INT
    --
    *nom : VARCHAR
    *prenom : VARCHAR
    *poste : VARCHAR
}

entity Fournisseur {
    *id_fournisseur : INT
    --
    *nom : VARCHAR
    *telephone : VARCHAR
    *ville : VARCHAR
}

entity Medicament {
    *id_medicament : INT
    --
    *nom : VARCHAR
    *prix : DECIMAL
    *quantite_stock : INT
    *ordonnance_requise : BOOLEAN
}

entity Ordonnance {
    *id_ordonnance : INT
    --
    *date_emission : DATE
}

entity Vente {
    *id_vente : INT
    --
    *date_vente : DATE
}

Client "1" -- "0..*" Ordonnance : possède >
Medecin "1" -- "0..*" Ordonnance : rédige >
Fournisseur "1" -- "0..*" Medicament : fournit >
Client "1" -- "0..*" Vente : effectue >
Employe "1" -- "0..*" Vente : enregistre >
Ordonnance "0..*" -- "1..*" Medicament : prescrit >
(Ordonnance, Medicament) .. Prescription
Vente "0..*" -- "1..*" Medicament : contient >
(Vente, Medicament) .. LigneVente

class Prescription {
    *quantite : INT
    *posologie : VARCHAR
}

class LigneVente {
    *quantite : INT
}
@enduml
```

## Modèle physique

![Modèle physique](pharmaciebd_physique.png)

```plantuml
@startuml
skinparam classIconStyle false
hide empty methods
hide empty fields

!define TABLE(name,desc) class name as "desc" << (T,#FFAAAA) >>
!define PK(x) <u>x</u>
!define FK(x) <i>x</i>

TABLE(client, "client") {
    *PK(id_client) : INTEGER
    --
    *nom : VARCHAR(100)
    *prenom : VARCHAR(100)
    *telephone : VARCHAR(20)
    date_naissance : DATE
}

TABLE(medecin, "medecin") {
    *PK(id_medecin) : INTEGER
    --
    *nom : VARCHAR(100)
    *prenom : VARCHAR(100)
    *specialite : VARCHAR(100)
}

TABLE(employe, "employe") {
    *PK(id_employe) : INTEGER
    --
    *nom : VARCHAR(100)
    *prenom : VARCHAR(100)
    *poste : VARCHAR(50)
}

TABLE(fournisseur, "fournisseur") {
    *PK(id_fournisseur) : INTEGER
    --
    *nom : VARCHAR(100)
    *telephone : VARCHAR(20)
    *ville : VARCHAR(100)
}

TABLE(medicament, "medicament") {
    *PK(id_medicament) : INTEGER
    --
    *FK(id_fournisseur) : INTEGER
    *nom : VARCHAR(100)
    *prix : NUMERIC(8,2)
    *quantite_stock : INTEGER
    *ordonnance_requise : BOOLEAN
}

TABLE(ordonnance, "ordonnance") {
    *PK(id_ordonnance) : INTEGER
    --
    *FK(id_client) : INTEGER
    *FK(id_medecin) : INTEGER
    *date_emission : DATE
}

TABLE(vente, "vente") {
    *PK(id_vente) : INTEGER
    --
    *FK(id_client) : INTEGER
    *FK(id_employe) : INTEGER
    *date_vente : DATE
}

TABLE(prescription, "prescription") {
    *PK(FK(id_ordonnance)) : INTEGER
    *PK(FK(id_medicament)) : INTEGER
    --
    *quantite : INTEGER
    *posologie : VARCHAR(200)
}

TABLE(ligne_vente, "ligne_vente") {
    *PK(FK(id_vente)) : INTEGER
    *PK(FK(id_medicament)) : INTEGER
    --
    *quantite : INTEGER
}

fournisseur "1" -- "0..*" medicament : id_fournisseur >
client "1" -- "0..*" ordonnance : id_client >
medecin "1" -- "0..*" ordonnance : id_medecin >
client "1" -- "0..*" vente : id_client >
employe "1" -- "0..*" vente : id_employe >
ordonnance "1" -- "1..*" prescription : id_ordonnance >
medicament "1" -- "0..*" prescription : id_medicament >
vente "1" -- "1..*" ligne_vente : id_vente >
medicament "1" -- "0..*" ligne_vente : id_medicament >
@enduml
```

## Description des entités et associations

Le modèle logique contient 7 entités et 2 associations plusieurs-à-plusieurs. Dans le modèle physique, chaque entité
devient une table et chaque association plusieurs-à-plusieurs devient une table d'association, pour un total de
9 tables.

### Tables

| Table | Description | Clé primaire | Clés étrangères | Contraintes importantes |
|---|---|---|---|---|
| `client` | Clients de la pharmacie | `id_client` | — | `telephone` unique |
| `medecin` | Médecins qui rédigent les ordonnances | `id_medecin` | — | — |
| `employe` | Employés qui enregistrent les ventes | `id_employe` | — | `poste` : Pharmacien, Technicien ou Caissier |
| `fournisseur` | Entreprises qui fournissent les médicaments | `id_fournisseur` | — | `nom` unique |
| `medicament` | Médicaments vendus | `id_medicament` | `id_fournisseur` | `nom` unique, `prix >= 0`, `quantite_stock >= 0` |
| `ordonnance` | Ordonnances écrites par un médecin pour un client | `id_ordonnance` | `id_client`, `id_medecin` | — |
| `vente` | Ventes faites au comptoir | `id_vente` | `id_client`, `id_employe` | — |
| `prescription` | Médicaments d'une ordonnance (N:M) | (`id_ordonnance`, `id_medicament`) | `id_ordonnance`, `id_medicament` | `quantite > 0` |
| `ligne_vente` | Médicaments d'une vente (N:M) | (`id_vente`, `id_medicament`) | `id_vente`, `id_medicament` | `quantite > 0` |

### Associations

| Association | Cardinalité | Mise en œuvre |
|---|---|---|
| Fournisseur fournit Médicament | 1 — 0..* | `medicament.id_fournisseur` |
| Client possède Ordonnance | 1 — 0..* | `ordonnance.id_client` |
| Médecin rédige Ordonnance | 1 — 0..* | `ordonnance.id_medecin` |
| Client effectue Vente | 1 — 0..* | `vente.id_client` |
| Employé enregistre Vente | 1 — 0..* | `vente.id_employe` |
| Ordonnance prescrit Médicament | 0..* — 1..* | table `prescription` (avec `quantite` et `posologie`) |
| Vente contient Médicament | 0..* — 1..* | table `ligne_vente` (avec `quantite`) |

Les associations un-à-plusieurs sont faites avec une clé étrangère du côté « plusieurs ». Les associations
plusieurs-à-plusieurs deviennent des tables d'association dont la clé primaire est composée des deux clés étrangères.
Quand une ordonnance ou une vente est supprimée, ses lignes dans `prescription` ou `ligne_vente` sont supprimées
aussi (`on delete cascade`).

## Installation et utilisation

### Prérequis

- PostgreSQL (version 14 ou plus récente)
- Un client SQL : DataGrip, pgAdmin ou `psql`

### Création de la base

Le script de création crée lui-même le schéma `pharmaciebd`. Il commence par
`drop schema if exists pharmaciebd cascade;`, puis `create schema pharmaciebd;` et
`set search_path to pharmaciebd;`. On peut donc l'exécuter dans n'importe quelle base PostgreSQL, et le relancer pour
remettre la base à zéro.

### Ordre d'exécution des scripts

| Ordre | Fichier | Rôle |
|---|---|---|
| 1 | `pharmaciebd_create.sql` | Crée le schéma `pharmaciebd` et ses 9 tables avec leurs contraintes |
| 2 | `pharmaciebd_insert.sql` | Ajoute les données de test (au moins 5 lignes par table) |
| 3 | `pharmaciebd_select.sql` | Exécute les requêtes de démonstration |

Les scripts d'insertion et de requêtes commencent par `set search_path to pharmaciebd;`, pour que les tables soient
trouvées dans le bon schéma.

Avec `psql` :

```bash
psql -d postgres -f pharmaciebd_create.sql
psql -d postgres -f pharmaciebd_insert.sql
psql -d postgres -f pharmaciebd_select.sql
```

Avec DataGrip : ouvrir chaque fichier dans l'ordre, choisir la connexion PostgreSQL, puis faire un clic droit et
choisir **Run**.

## Exemples de requêtes

Toutes les requêtes se trouvent dans `pharmaciebd_select.sql`. Elles supposent que `set search_path to pharmaciebd;`
a déjà été exécuté.

### 1. Médicaments qui demandent une ordonnance (WHERE, ORDER BY)

Affiche les médicaments vendus seulement sur ordonnance, du plus cher au moins cher.

```sql
select nom, prix, quantite_stock
from medicament
where ordonnance_requise = true
order by prix desc;
```

### 2. Médicaments et leur fournisseur (INNER JOIN)

Relie chaque médicament à son fournisseur.

```sql
select m.nom, m.prix, f.nom as fournisseur
from medicament m
    inner join fournisseur f on f.id_fournisseur = m.id_fournisseur
order by f.nom, m.nom;
```

### 3. Nombre de ventes par employé (LEFT JOIN, GROUP BY)

Le `left join` garde aussi les employés qui n'ont fait aucune vente. Ils apparaissent avec 0.

```sql
select e.prenom, e.nom, count(v.id_vente) as nb_ventes
from employe e
    left join vente v on v.id_employe = e.id_employe
group by e.id_employe, e.prenom, e.nom
order by nb_ventes desc;
```

### 4. Fournisseurs et leurs médicaments (RIGHT JOIN)

Le `right join` garde tous les fournisseurs, même ceux qui ne fournissent encore aucun médicament
(le médicament est alors vide).

```sql
select f.nom as fournisseur, m.nom as medicament
from medicament m
    right join fournisseur f on f.id_fournisseur = m.id_fournisseur
order by f.nom;
```

### 5. Clients qui ont fait au moins 2 ventes (GROUP BY, HAVING)

`having` filtre le résultat du `count`, après le regroupement.

```sql
select c.prenom, c.nom, count(v.id_vente) as nb_ventes
from client c
    inner join vente v on v.id_client = c.id_client
group by c.id_client, c.prenom, c.nom
having count(v.id_vente) >= 2;
```

### 6. Médicaments jamais vendus (sous-requête NOT IN)

La sous-requête donne la liste des médicaments présents dans au moins une vente. On garde ceux qui n'y sont pas.

```sql
select nom
from medicament
where id_medicament not in (select id_medicament from ligne_vente);
```

### 7. Médicaments plus chers que la moyenne (sous-requête scalaire)

La sous-requête calcule le prix moyen, puis on compare chaque médicament à cette valeur.

```sql
select nom, prix
from medicament
where prix > (select avg(prix) from medicament)
order by prix desc;
```

### 8. Classement des médicaments les plus vendus (RANK)

`rank()` donne un rang selon la quantité vendue. Les médicaments à égalité ont le même rang.

```sql
select m.nom, sum(lv.quantite) as quantite_vendue,
       rank() over (order by sum(lv.quantite) desc) as rang
from medicament m
    inner join ligne_vente lv on lv.id_medicament = m.id_medicament
group by m.id_medicament, m.nom;
```

### 9. Ventes de plus de 25 $ (requête complexe : 4 tables, calcul, GROUP BY, HAVING)

Calcule le total de chaque vente (quantité × prix) et garde seulement les ventes de plus de 25 $.

```sql
select v.id_vente, v.date_vente, c.prenom, c.nom, sum(lv.quantite * m.prix) as total
from vente v
    inner join client c on c.id_client = v.id_client
    inner join ligne_vente lv on lv.id_vente = v.id_vente
    inner join medicament m on m.id_medicament = lv.id_medicament
group by v.id_vente, v.date_vente, c.prenom, c.nom
having sum(lv.quantite * m.prix) > 25
order by total desc;
```

### 10. Médecins qui prescrivent des médicaments sur ordonnance (requête complexe : jointures, sous-requête, GROUP BY)

Compte, pour chaque médecin, les ordonnances qui contiennent au moins un médicament qui demande une ordonnance.

```sql
select md.prenom, md.nom, count(o.id_ordonnance) as nb_ordonnances
from medecin md
    inner join ordonnance o on o.id_medecin = md.id_medecin
where o.id_ordonnance in (select p.id_ordonnance
                          from prescription p
                              inner join medicament m on m.id_medicament = p.id_medicament
                          where m.ordonnance_requise = true)
group by md.id_medecin, md.prenom, md.nom
order by nb_ordonnances desc;
```

### 11. Classement des clients selon le montant dépensé (requête complexe : 4 tables, calcul, RANK)

Additionne tout ce que chaque client a dépensé, puis le classe avec `rank()`.

```sql
select c.prenom, c.nom, sum(lv.quantite * m.prix) as total_depense,
       rank() over (order by sum(lv.quantite * m.prix) desc) as rang
from client c
    inner join vente v on v.id_client = c.id_client
    inner join ligne_vente lv on lv.id_vente = v.id_vente
    inner join medicament m on m.id_medicament = lv.id_medicament
group by c.id_client, c.prenom, c.nom;
```
