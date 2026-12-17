
-- Données de test
SET search_path TO ecommerce;

INSERT INTO CUSTOMER (nom_client, adresse_client, email)
VALUES
('Thomas', 'Québec', 'thomas@gmail.com'),
('Emma', 'Montréal', 'emma@gmail.com'),
('Alexandre', 'Drummondville', 'alexandre@gmail.com'),
('Sarah', 'Sherbrooke', 'sarah@gmail.com'),
('Nicolas', 'Trois-Rivières', 'nicolas@gmail.com');

-- Electromenager n'a aucun produit : utile pour le LEFT JOIN (requête 2)
INSERT INTO CATEGORY (nom_categorie)
VALUES
('Informatique'),
('Telephones'),
('Vetements'),
('Electromenager'),
('Accessoires');

INSERT INTO PRODUCT (id_categorie, nom_produit, prix)
VALUES
(1, 'Ordinateur portable', 899.99),
(1, 'Clavier mecanique', 79.99),
(2, 'Telephone Samsung', 699.99),
(3, 'T-shirt', 25.99),
(5, 'Souris sans fil', 39.99);

INSERT INTO ORDERS (id_client, date_commande, statut, prix_total)
VALUES
(1, '2026-12-06 10:00:00', 'En preparation', 899.99),
(2, '2026-12-06 11:00:00', 'Expediee', 79.99),
(3, '2026-12-07 12:00:00', 'Expediee', 699.99),
(4, '2026-12-07 13:00:00', 'Livree', 25.99),
(5, '2026-12-08 14:00:00', 'Expediee', 39.99);

INSERT INTO ORDER_ITEM (id_commande, id_produit, quantite, prix_unitaire)
VALUES
(1, 1, 1, 899.99),
(2, 2, 1, 79.99),
(3, 3, 1, 699.99),
(4, 4, 1, 25.99),
(5, 5, 1, 39.99);

-- DHL n'a aucune livraison : utile pour le RIGHT JOIN (requête 3)
INSERT INTO CARRIER (telephone, nom_entreprise)
VALUES
('8195551001', 'Postes Canada'),
('5145552002', 'FedEx'),
('4185553003', 'UPS'),
('4505554004', 'Purolator'),
('4385555005', 'Intelcom'),
('8195556006', 'DHL');

-- La commande 1 est payée en deux versements (requête 5)
INSERT INTO PAYMENT (id_commande, montant_paye, date_paiement, methode_paiement, statut_paiement)
VALUES
(1, 500.00, '2026-12-06 10:15:00', 'Carte bancaire', 'Partiel'),
(1, 399.99, '2026-12-06 11:00:00', 'Carte bancaire', 'Complete'),
(2, 79.99, '2026-12-06 11:15:00', 'PayPal', 'Complete'),
(3, 699.99, '2026-12-07 12:15:00', 'Carte bancaire', 'Complete'),
(4, 25.99, '2026-12-07 13:15:00', 'Virement', 'Complete'),
(5, 39.99, '2026-12-08 14:15:00', 'Carte bancaire', 'Complete');

INSERT INTO DELIVERY (id_commande, id_livreur, adresse_livraison, date_livraison, statut_livraison)
VALUES
(1, 1, 'Québec', '2026-12-09 10:00:00', 'En preparation'),
(2, 2, 'Montréal', '2026-12-09 11:00:00', 'Expediee'),
(3, 3, 'Drummondville', '2026-12-10 12:00:00', 'En transit'),
(4, 4, 'Sherbrooke', '2026-12-10 13:00:00', 'Livree'),
(5, 5, 'Trois-Rivières', '2026-12-11 14:00:00', 'En transit');

-- Les avis sont écrits après l'achat du produit
INSERT INTO AVIS (id_produit, id_client, note, commentaire, date_avis)
VALUES
(1, 1, 5, 'Très rapide, parfait pour mes études', '2026-12-12 10:00:00'),
(2, 2, 4, 'Bon clavier, un peu bruyant', '2026-12-12 11:30:00'),
(3, 3, 4, 'Bon téléphone pour le prix', '2026-12-13 14:00:00'),
(4, 4, 2, 'Le tissu est trop mince', '2026-12-13 09:15:00'),
(5, 5, 3, NULL, '2026-12-14 16:45:00');
