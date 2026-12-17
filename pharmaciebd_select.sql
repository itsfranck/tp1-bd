-- Sélection du schéma
set search_path to pharmaciebd;

-- Médicaments sur ordonnance triés par prix décroissant
select nom, prix, quantite_stock
from medicament
where ordonnance_requise = true
order by prix desc;

-- Médicaments et leur fournisseur
select m.nom, m.prix, f.nom as fournisseur
from medicament m
    inner join fournisseur f on f.id_fournisseur = m.id_fournisseur
order by f.nom, m.nom;

-- Nombre de ventes par employé (incluant ceux sans vente)
select e.prenom, e.nom, count(v.id_vente) as nb_ventes
from employe e
    left join vente v on v.id_employe = e.id_employe
group by e.id_employe, e.prenom, e.nom
order by nb_ventes desc;

-- Tous les fournisseurs et leurs médicaments associés
select f.nom as fournisseur, m.nom as medicament
from medicament m
    right join fournisseur f on f.id_fournisseur = m.id_fournisseur
order by f.nom;

-- Clients ayant effectué au moins 2 ventes
select c.prenom, c.nom, count(v.id_vente) as nb_ventes
from client c
    inner join vente v on v.id_client = c.id_client
group by c.id_client, c.prenom, c.nom
having count(v.id_vente) >= 2;

-- Médicaments jamais vendus
select nom
from medicament
where id_medicament not in (select id_medicament from ligne_vente);

-- Médicaments plus chers que la moyenne
select nom, prix
from medicament
where prix > (select avg(prix) from medicament)
order by prix desc;

-- Classement des médicaments par quantité vendue
select m.nom, sum(lv.quantite) as quantite_vendue,
       rank() over (order by sum(lv.quantite) desc) as rang
from medicament m
    inner join ligne_vente lv on lv.id_medicament = m.id_medicament
group by m.id_medicament, m.nom;

-- Ventes dont le montant total dépasse 25 $
select v.id_vente, v.date_vente, c.prenom, c.nom, sum(lv.quantite * m.prix) as total
from vente v
    inner join client c on c.id_client = v.id_client
    inner join ligne_vente lv on lv.id_vente = v.id_vente
    inner join medicament m on m.id_medicament = lv.id_medicament
group by v.id_vente, v.date_vente, c.prenom, c.nom
having sum(lv.quantite * m.prix) > 25
order by total desc;

-- Nombre d'ordonnances contenant un médicament requis par médecin
select md.prenom, md.nom, count(o.id_ordonnance) as nb_ordonnances
from medecin md
    inner join ordonnance o on o.id_medecin = md.id_medecin
where o.id_ordonnance in (select p.id_ordonnance
                          from prescription p
                              inner join medicament m on m.id_medicament = p.id_medicament
                          where m.ordonnance_requise = true)
group by md.id_medecin, md.prenom, md.nom
order by nb_ordonnances desc;

-- Classement des clients selon le total dépensé
select c.prenom, c.nom, sum(lv.quantite * m.prix) as total_depense,
       rank() over (order by sum(lv.quantite * m.prix) desc) as rang
from client c
    inner join vente v on v.id_client = c.id_client
    inner join ligne_vente lv on lv.id_vente = v.id_vente
    inner join medicament m on m.id_medicament = lv.id_medicament
group by c.id_client, c.prenom, c.nom;
