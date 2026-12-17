SET search_path TO ecommerce;



-- 1. INNER JOIN : chaque produit avec le nom de sa catégorie
SELECT p.nom_produit, p.prix, cat.nom_categorie
FROM PRODUCT p
INNER JOIN CATEGORY cat ON cat.id_categorie = p.id_categorie;

-- 2. LEFT JOIN : toutes les catégories, même celles qui n'ont aucun produit
-- (Electromenager apparaît avec un produit vide)
SELECT cat.nom_categorie, p.nom_produit
FROM CATEGORY cat
LEFT JOIN PRODUCT p ON p.id_categorie = cat.id_categorie;

-- 3. RIGHT JOIN : tous les livreurs, même ceux qui n'ont aucune livraison
-- (DHL apparaît sans commande)
SELECT ca.nom_entreprise, d.id_commande, d.statut_livraison
FROM DELIVERY d
RIGHT JOIN CARRIER ca ON ca.id_livreur = d.id_livreur;

-- 4. WHERE + ORDER BY : produits de plus de 50 $, du plus cher au moins cher
SELECT nom_produit, prix
FROM PRODUCT
WHERE prix > 50
ORDER BY prix DESC;

-- 5. GROUP BY + HAVING : commandes payées en plusieurs versements
SELECT id_commande, COUNT(*) AS nb_paiements
FROM PAYMENT
GROUP BY id_commande
HAVING COUNT(*) > 1;

-- 6. Sous-requête : produits plus chers que le prix moyen
SELECT nom_produit, prix
FROM PRODUCT
WHERE prix > (SELECT AVG(prix) FROM PRODUCT);

-- 7. RANK : classement des produits du plus cher au moins cher
SELECT nom_produit, prix,
       RANK() OVER (ORDER BY prix DESC) AS rang
FROM PRODUCT;

-- 8. GROUP BY + ORDER BY : nombre de paiements et montant total par méthode de paiement
SELECT methode_paiement,
       COUNT(*) AS nb_paiements,
       SUM(montant_paye) AS total_paye
FROM PAYMENT
GROUP BY methode_paiement
ORDER BY total_paye DESC;



-- 9. INNER JOIN (3 tables) + GROUP BY + HAVING + ORDER BY
-- Chiffre d'affaires par catégorie, seulement pour les catégories qui ont vendu plus de 50 $
SELECT cat.nom_categorie,
       SUM(i.quantite * i.prix_unitaire) AS chiffre_affaires
FROM CATEGORY cat
INNER JOIN PRODUCT p ON p.id_categorie = cat.id_categorie
INNER JOIN ORDER_ITEM i ON i.id_produit = p.id_produit
GROUP BY cat.nom_categorie
HAVING SUM(i.quantite * i.prix_unitaire) > 50
ORDER BY chiffre_affaires DESC;

-- 10. INNER JOIN + sous-requête + WHERE + ORDER BY
-- Commandes dont le montant est plus élevé que la moyenne des commandes, avec le nom du client
SELECT c.nom_client, o.id_commande, o.prix_total
FROM ORDERS o
INNER JOIN CUSTOMER c ON c.id_client = o.id_client
WHERE o.prix_total > (SELECT AVG(prix_total) FROM ORDERS)
ORDER BY o.prix_total DESC;

-- 11. INNER JOIN (3 tables) + WHERE + GROUP BY + ORDER BY
-- Montant total payé par chaque client pour ses commandes déjà expédiées ou livrées,
-- du plus grand au plus petit
SELECT c.nom_client, SUM(pa.montant_paye) AS total_paye
FROM CUSTOMER c
INNER JOIN ORDERS o ON o.id_client = c.id_client
INNER JOIN PAYMENT pa ON pa.id_commande = o.id_commande
WHERE o.statut IN ('Expediee', 'Livree')
GROUP BY c.nom_client
ORDER BY total_paye DESC;

-- 12. INNER JOIN + RANK + PARTITION BY
-- Classement des produits par prix à l'intérieur de chaque catégorie
SELECT cat.nom_categorie, p.nom_produit, p.prix,
       RANK() OVER (PARTITION BY cat.nom_categorie ORDER BY p.prix DESC) AS rang_dans_categorie
FROM PRODUCT p
INNER JOIN CATEGORY cat ON cat.id_categorie = p.id_categorie
ORDER BY cat.nom_categorie, rang_dans_categorie;

-- 13. INNER JOIN (3 tables) + GROUP BY + ORDER BY
-- Note moyenne de chaque produit avec le nom de sa catégorie, de la meilleure à la pire
SELECT p.nom_produit, cat.nom_categorie,
       COUNT(a.id_avis) AS nb_avis,
       ROUND(AVG(a.note), 1) AS note_moyenne
FROM PRODUCT p
INNER JOIN CATEGORY cat ON cat.id_categorie = p.id_categorie
INNER JOIN AVIS a ON a.id_produit = p.id_produit
GROUP BY p.nom_produit, cat.nom_categorie
ORDER BY note_moyenne DESC;
