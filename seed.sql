INSERT INTO visiteur (id, nom, prenom, societe) VALUES
(1, 'Trafalgar', 'Law', 'Apple'),
(2, 'Hinata', 'Shoyo', 'Nike'),
(3, 'Diallo', 'Fatou', 'Société Générale'),
(4, 'Zola', 'Emile', 'Audible'),
(5, 'Yamal', 'Lamine', 'Adidas');

INSERT INTO recevoir (id, visiteur_id, employe_id, date_visite, motif) VALUES
(1, 1, 5, '2026-05-06', 'reunion'),   
(2, 2, 6, '2026-05-12', 'livraison'), 
(3, 2, 7, '2026-05-13', 'entretien'),  
(4, 3, 8, '2026-05-20', 'reunion'),    
(5, 4, 9, '2026-05-21', 'autre'),      
(6, 5, 5, '2026-05-28', 'livraison'), 
(7, 1, 6, '2026-06-02', 'reunion'),   
(8, 2, 7, '2026-06-04', 'entretien'),  
(9, 4, 8, '2026-06-09', 'reunion'),    
(10, 5, 9, '2026-06-11', 'livraison');  