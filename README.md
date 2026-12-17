# Base de données e-commerce

Projet de conception et d'implémentation d'une base de données relationnelle avec PostgreSQL.
Cours 420-3N3-DM — Bases de données.

Réalisé individuellement par Dolphe Chedid Zida (DA 2448287).

## 1. Description générale

### Contexte et objectifs

Cette base de données sert à une boutique en ligne québécoise qui vend des produits de plusieurs catégories (informatique, téléphones, vêtements, accessoires, électroménager).
Elle conserve les clients, le catalogue, les commandes, les paiements, les livraisons et les avis laissés par les clients.

L'objectif est de pouvoir suivre une commande du début à la fin : le client choisit des produits, paie (en un ou plusieurs versements), puis la commande est confiée à un livreur. Une fois le produit reçu, le client peut laisser un avis avec une note.

### Fonctionnalités à supporter

- Gérer les clients (nom, adresse, courriel unique).
- Gérer un catalogue de produits classés par catégorie.
- Enregistrer les commandes et leurs lignes (produit, quantité, prix unitaire au moment de l'achat).
- Enregistrer un ou plusieurs paiements par commande (paiement partiel possible).
- Suivre la livraison d'une commande et le livreur qui s'en occupe.
- Permettre aux clients de laisser des avis sur les produits (note de 1 à 5 et commentaire).
- Produire des statistiques : chiffre d'affaires par catégorie, montants payés par client et par méthode de paiement, note moyenne des produits, classement des produits par prix.

### Entités et associations principales

| Entité | Table | Rôle |
|---|---|---|
| CUSTOMER | `customer` | Client de la boutique |
| CATEGORY | `category` | Catégorie de produits |
| PRODUCT | `product` | Produit vendu |
| AVIS | `avis` | Avis d'un client sur un produit (note et commentaire) |
| ORDERS | `orders` | Commande passée par un client |
| ORDER_ITEM | `order_item` | Ligne d'une commande (un produit et sa quantité) |
| PAYMENT | `payment` | Paiement d'une commande |
| CARRIER | `carrier` | Entreprise de livraison |
| DELIVERY | `delivery` | Livraison d'une commande |

- Un client **passe** des commandes et **écrit** des avis.
- Une catégorie **regroupe** des produits.
- Un produit **reçoit** des avis et **apparaît dans** des lignes de commande.
- Une commande **contient** des lignes, **est payée par** des paiements et **est livrée par** au plus une livraison.
- Un livreur **effectue** des livraisons.

## 2. Modèle logique

![Modèle logique](nombd_logique.png)

```plantuml
@startuml

entity CUSTOMER {
    id_client
    nom_client
    adresse_client
    email
}

entity PRODUCT {
    id_produit
    nom_produit
    prix
}

entity CATEGORY {
    id_categorie
    nom_categorie
}

entity AVIS {
    id_avis
    note
    commentaire
    date_avis
}

entity ORDERS {
    id_commande
    date_commande
    statut
    prix_total
}

entity ORDER_ITEM {
    id_ligne_commande
    quantite
    prix_unitaire
}

entity CARRIER {
    id_livreur
    telephone
    nom_entreprise
}

entity PAYMENT {
    id_paiement
    montant_paye
    date_paiement
    methode_paiement
    statut_paiement
}

entity DELIVERY {
    id_livraison
    adresse_livraison
    date_livraison
    statut_livraison
}

CUSTOMER "1" -- "0..*" ORDERS : passe >
CUSTOMER "1" -- "0..*" AVIS : écrit >
CATEGORY "1" -- "0..*" PRODUCT : regroupe >
PRODUCT "1" -- "0..*" AVIS : reçoit >
PRODUCT "1" -- "0..*" ORDER_ITEM : apparaît dans >
ORDERS "1" -- "1..*" ORDER_ITEM : contient >
ORDERS "1" -- "0..*" PAYMENT : est payée par >
ORDERS "1" -- "0..1" DELIVERY : est livrée par >
CARRIER "1" -- "0..*" DELIVERY : effectue >

@enduml
```

## 3. Modèle physique

![Modèle physique](nombd_physique.png)

Les attributs marqués d'une `*` sont obligatoires (NOT NULL). Les clés primaires sont soulignées et les clés étrangères sont en italique.

```plantuml
@startuml

!define TABLE(name,desc) class name as "desc" << (T,#FFAAAA) >>
!define PK(x) <u>x</u>
!define FK(x) <i>x</i>

skinparam classIconStyle false
hide empty methods
hide empty fields

' * = NOT NULL

TABLE(CUSTOMER, "CUSTOMER") {
    *PK(id_client) : INT
    *nom_client : VARCHAR(100)
    *adresse_client : VARCHAR(255)
    *email : VARCHAR(150) <<UNIQUE>>
}

TABLE(PRODUCT, "PRODUCT") {
    *PK(id_produit) : INT
    *FK(id_categorie) : INT
    *nom_produit : VARCHAR(150)
    *prix : DECIMAL(10,2)
}

TABLE(CATEGORY, "CATEGORY") {
    *PK(id_categorie) : INT
    *nom_categorie : VARCHAR(150) <<UNIQUE>>
}

TABLE(AVIS, "AVIS") {
    *PK(id_avis) : INT
    *FK(id_produit) : INT
    *FK(id_client) : INT
    *note : INT
    commentaire : VARCHAR(255)
    *date_avis : TIMESTAMP
}

TABLE(ORDERS, "ORDERS") {
    *PK(id_commande) : INT
    *FK(id_client) : INT
    *date_commande : TIMESTAMP
    *statut : VARCHAR(30)
    *prix_total : DECIMAL(10,2)
}

TABLE(ORDER_ITEM, "ORDER_ITEM") {
    *PK(id_ligne_commande) : INT
    *FK(id_commande) : INT
    *FK(id_produit) : INT
    *quantite : INT
    *prix_unitaire : DECIMAL(10,2)
}

TABLE(CARRIER, "CARRIER") {
    *PK(id_livreur) : INT
    *telephone : VARCHAR(20)
    *nom_entreprise : VARCHAR(100)
}

TABLE(PAYMENT, "PAYMENT") {
    *PK(id_paiement) : INT
    *FK(id_commande) : INT
    *montant_paye : DECIMAL(10,2)
    *date_paiement : TIMESTAMP
    *methode_paiement : VARCHAR(50)
    *statut_paiement : VARCHAR(30)
}

TABLE(DELIVERY, "DELIVERY") {
    *PK(id_livraison) : INT
    *FK(id_commande) : INT <<UNIQUE>>
    *FK(id_livreur) : INT
    *adresse_livraison : VARCHAR(255)
    *date_livraison : TIMESTAMP
    *statut_livraison : VARCHAR(30)
}

CUSTOMER "1" -- "0..*" ORDERS : id_client >
CUSTOMER "1" -- "0..*" AVIS : id_client >
CATEGORY "1" -- "0..*" PRODUCT : id_categorie >
PRODUCT "1" -- "0..*" AVIS : id_produit >
PRODUCT "1" -- "0..*" ORDER_ITEM : id_produit >
ORDERS "1" -- "1..*" ORDER_ITEM : id_commande >
ORDERS "1" -- "0..*" PAYMENT : id_commande >
ORDERS "1" -- "0..1" DELIVERY : id_commande >
CARRIER "1" -- "0..*" DELIVERY : id_livreur >

@enduml
```

## 4. Description détaillée des entités et associations

### Entités

**CUSTOMER (`customer`)** : un client de la boutique.
- `id_client` : identifiant unique, généré automatiquement (clé primaire).
- `nom_client` : nom du client (obligatoire).
- `adresse_client` : ville ou adresse du client (obligatoire).
- `email` : courriel du client (obligatoire et unique : deux clients ne peuvent pas avoir le même courriel).

**CATEGORY (`category`)** : une catégorie de produits (Informatique, Téléphones, etc.).
- `id_categorie` : identifiant unique (clé primaire).
- `nom_categorie` : nom de la catégorie (obligatoire et unique).

**PRODUCT (`product`)** : un produit vendu par la boutique.
- `id_produit` : identifiant unique (clé primaire).
- `id_categorie` : catégorie du produit (clé étrangère vers CATEGORY).
- `nom_produit` : nom du produit (obligatoire).
- `prix` : prix de vente actuel, en dollars (ne peut pas être négatif).

**AVIS (`avis`)** : un avis laissé par un client sur un produit.
- `id_avis` : identifiant unique (clé primaire).
- `id_produit` : produit évalué (clé étrangère vers PRODUCT).
- `id_client` : client qui a écrit l'avis (clé étrangère vers CUSTOMER).
- `note` : note de 1 à 5 (obligatoire, vérifiée par un CHECK).
- `commentaire` : texte de l'avis (facultatif).
- `date_avis` : date et heure de l'avis.

**ORDERS (`orders`)** : une commande passée par un client.
- `id_commande` : identifiant unique (clé primaire).
- `id_client` : client qui a passé la commande (clé étrangère vers CUSTOMER).
- `date_commande` : date et heure de la commande.
- `statut` : état de la commande (En preparation, Expediee, Livree).
- `prix_total` : montant total de la commande.

**ORDER_ITEM (`order_item`)** : une ligne de commande, c'est-à-dire un produit dans une commande. Elle permet à une commande de contenir plusieurs produits.
- `id_ligne_commande` : identifiant unique (clé primaire).
- `id_commande` : commande concernée (clé étrangère vers ORDERS).
- `id_produit` : produit commandé (clé étrangère vers PRODUCT).
- `quantite` : nombre d'unités commandées (plus grand que 0).
- `prix_unitaire` : prix au moment de l'achat. Il est gardé ici parce que le prix du produit peut changer plus tard.

**PAYMENT (`payment`)** : un paiement fait pour une commande.
- `id_paiement` : identifiant unique (clé primaire).
- `id_commande` : commande payée (clé étrangère vers ORDERS).
- `montant_paye` : montant de ce paiement (plus grand que 0).
- `date_paiement` : date et heure du paiement.
- `methode_paiement` : carte bancaire, PayPal, virement, etc.
- `statut_paiement` : Partiel ou Complete.

**CARRIER (`carrier`)** : une entreprise de livraison.
- `id_livreur` : identifiant unique (clé primaire).
- `telephone` : numéro de téléphone (obligatoire).
- `nom_entreprise` : nom de l'entreprise (Postes Canada, FedEx, etc.) (obligatoire).

**DELIVERY (`delivery`)** : la livraison d'une commande.
- `id_livraison` : identifiant unique (clé primaire).
- `id_commande` : commande livrée (clé étrangère vers ORDERS, unique : une commande a au plus une livraison).
- `id_livreur` : livreur responsable (clé étrangère vers CARRIER).
- `adresse_livraison` : adresse où livrer.
- `date_livraison` : date prévue ou réelle de livraison.
- `statut_livraison` : En preparation, Expediee, En transit, Livree.

### Associations

| Association | Cardinalité | Explication |
|---|---|---|
| CUSTOMER passe ORDERS | 1 → 0..* | Un client peut passer plusieurs commandes ; une commande appartient à un seul client. |
| CUSTOMER écrit AVIS | 1 → 0..* | Un client peut écrire plusieurs avis ; un avis est écrit par un seul client. |
| CATEGORY regroupe PRODUCT | 1 → 0..* | Une catégorie regroupe plusieurs produits ; un produit est dans une seule catégorie. |
| PRODUCT reçoit AVIS | 1 → 0..* | Un produit peut recevoir plusieurs avis ; un avis porte sur un seul produit. |
| PRODUCT apparaît dans ORDER_ITEM | 1 → 0..* | Un produit peut apparaître dans plusieurs lignes de commande. |
| ORDERS contient ORDER_ITEM | 1 → 1..* | Une commande contient au moins une ligne. ORDER_ITEM fait le lien entre ORDERS et PRODUCT (plusieurs à plusieurs). |
| ORDERS est payée par PAYMENT | 1 → 0..* | Une commande peut être payée en plusieurs versements (par exemple la commande 1). |
| ORDERS est livrée par DELIVERY | 1 → 0..1 | Une commande a au plus une livraison (contrainte UNIQUE sur `delivery.id_commande`). |
| CARRIER effectue DELIVERY | 1 → 0..* | Un livreur peut faire plusieurs livraisons ; une livraison est faite par un seul livreur. |

## 5. Fichiers du projet

| Fichier | Contenu |
|---|---|
| `nombd_create.sql` | Création du schéma `ecommerce`, des 9 tables, des contraintes (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, CHECK) |
| `nombd_insert.sql` | Données de test (5 lignes ou plus par table) |
| `nombd_select.sql` | 13 requêtes de démonstration : 8 simples et 5 complexes |
| `nombd_logique.png` / `nombd_physique.png` | Diagrammes exportés depuis PlantUML |
| `model.logique.puml` / `model_physique.puml` | Code source PlantUML des diagrammes |
| `LICENSE.md` | Licence du projet |

## 6. Guide d'installation et d'utilisation

### Ce qu'il faut

- PostgreSQL
- DataGrip (ou un autre client SQL)

### Étapes

1. Dans DataGrip, se connecter au serveur PostgreSQL, sur la base `postgres` (ou une autre base existante).
2. Exécuter `nombd_create.sql`. Le script crée lui-même le schéma `ecommerce`, puis les tables et les contraintes.
3. Dans DataGrip, sélectionner le schéma `ecommerce` (menu des schémas en haut de l'éditeur) et rafraîchir la connexion pour que DataGrip reconnaisse les tables.
4. Exécuter `nombd_insert.sql` pour ajouter les données.
5. Exécuter `nombd_select.sql` pour voir les requêtes.

Attention : `nombd_create.sql` commence par `DROP SCHEMA IF EXISTS ecommerce CASCADE`. Si on le relance, toutes les tables sont recréées vides et il faut relancer `nombd_insert.sql`.

## 7. Requêtes de démonstration

Toutes les requêtes sont dans `nombd_select.sql`, chacune avec un commentaire qui explique ce qu'elle montre.

| # | Notion démontrée | Question |
|---|---|---|
| 1 | INNER JOIN | Chaque produit avec sa catégorie |
| 2 | LEFT JOIN | Toutes les catégories, même sans produit (Electromenager) |
| 3 | RIGHT JOIN | Tous les livreurs, même sans livraison (DHL) |
| 4 | WHERE, ORDER BY | Produits de plus de 50 $, du plus cher au moins cher |
| 5 | GROUP BY, HAVING | Commandes payées en plusieurs versements |
| 6 | Sous-requête | Produits plus chers que la moyenne |
| 7 | RANK() | Classement des produits par prix |
| 8 | GROUP BY, ORDER BY | Nombre de paiements et montant total par méthode de paiement |
| 9 | Complexe : JOIN + GROUP BY + HAVING + ORDER BY | Chiffre d'affaires par catégorie (plus de 50 $) |
| 10 | Complexe : JOIN + sous-requête + WHERE + ORDER BY | Commandes plus élevées que la moyenne, avec le client |
| 11 | Complexe : JOIN + WHERE + GROUP BY + ORDER BY | Montant payé par client pour les commandes expédiées ou livrées |
| 12 | Complexe : JOIN + RANK() + PARTITION BY | Classement des produits par prix dans chaque catégorie |
| 13 | Complexe : JOIN + GROUP BY + AVG + ORDER BY | Note moyenne de chaque produit |

### Exemples commentés

**Exemple 1 : LEFT JOIN (requête 2)**

Le `LEFT JOIN` garde toutes les catégories, même celles qui n'ont aucun produit. Electromenager apparaît donc avec un produit vide (NULL).

```sql
SELECT cat.nom_categorie, p.nom_produit
FROM CATEGORY cat
LEFT JOIN PRODUCT p ON p.id_categorie = cat.id_categorie;
```

**Exemple 2 : RIGHT JOIN (requête 3)**

Le `RIGHT JOIN` garde tous les livreurs de la table de droite (CARRIER). DHL n'a fait aucune livraison, il apparaît donc avec une commande vide (NULL).

```sql
SELECT ca.nom_entreprise, d.id_commande, d.statut_livraison
FROM DELIVERY d
RIGHT JOIN CARRIER ca ON ca.id_livreur = d.id_livreur;
```

**Exemple 3 : sous-requête (requête 6)**

La sous-requête calcule d'abord le prix moyen de tous les produits. La requête principale garde ensuite seulement les produits plus chers que cette moyenne.

```sql
SELECT nom_produit, prix
FROM PRODUCT
WHERE prix > (SELECT AVG(prix) FROM PRODUCT);
```

**Exemple 4 : requête complexe (requête 9)**

On relie trois tables pour calculer le chiffre d'affaires de chaque catégorie. `GROUP BY` regroupe les ventes par catégorie, `HAVING` garde seulement celles qui ont vendu plus de 50 $, et `ORDER BY` les classe de la plus rentable à la moins rentable.

```sql
SELECT cat.nom_categorie,
       SUM(i.quantite * i.prix_unitaire) AS chiffre_affaires
FROM CATEGORY cat
INNER JOIN PRODUCT p ON p.id_categorie = cat.id_categorie
INNER JOIN ORDER_ITEM i ON i.id_produit = p.id_produit
GROUP BY cat.nom_categorie
HAVING SUM(i.quantite * i.prix_unitaire) > 50
ORDER BY chiffre_affaires DESC;
```

**Exemple 5 : RANK avec PARTITION BY (requête 12)**

`PARTITION BY` recommence le classement dans chaque catégorie : le produit le plus cher de chaque catégorie a le rang 1.

```sql
SELECT cat.nom_categorie, p.nom_produit, p.prix,
       RANK() OVER (PARTITION BY cat.nom_categorie ORDER BY p.prix DESC) AS rang_dans_categorie
FROM PRODUCT p
INNER JOIN CATEGORY cat ON cat.id_categorie = p.id_categorie
ORDER BY cat.nom_categorie, rang_dans_categorie;
```
