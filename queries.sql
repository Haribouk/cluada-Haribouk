-- PHASE 1

-- Question 1 : la liste des employé·e·s avec le nom de leur service, triée par service puis par nom.
-- Observation : La liste des employés, regroupée en 7 services.
SELECT employe.nom, employe.prenom, service.nom AS service
FROM employe
JOIN service ON service.id = employe.service_id
ORDER BY service.nom, employe.nom;

-- Question 2 : le nombre d'employé·e·s par service.
-- Observation : Conseil 12, Data 6, Commercial 5, IT 4, Ressources Humaines 3, Comptabilité 3, Direction 2.
SELECT service.nom AS service, COUNT(*) AS nb_employes
FROM service
JOIN employe ON employe.service_id = service.id
GROUP BY service.id
ORDER BY nb_employes DESC;

-- Question 3 : le chiffre d'affaires total de la machine à café sur la période, en euros.
-- Observation : 904,60 € de chiffre d'affaires sur les 8 semaines.
SELECT SUM(prix_centimes)*0.01 AS chiffre_affaires_euros
FROM transaction_cafe;

-- Question 4 : le nombre de cafés tirés par boisson. Quelle est la boisson la plus populaire chez Adakor ?
-- Observation : espresso 431, chocolat 418, allongé 411, cappuccino 400, thé 396. L'espresso est la boisson la plus populaire.
SELECT boisson, COUNT(*) AS nb_cafes
FROM transaction_cafe
GROUP BY boisson
ORDER BY nb_cafes DESC;

-- Question 5 : le montant dépensé en café par personne (nom, prénom, total en euros), du plus au moins dépensier.
-- Observation : Petit Marc dépense 143,10 €, loin devant le deuxième. Le reste des employés dépensent moins de 30€ sur la période.
SELECT employe.nom, employe.prenom, SUM(transaction_cafe.prix_centimes)*0.01 AS montant_total
FROM employe
JOIN transaction_cafe ON transaction_cafe.employe_id = employe.id
GROUP BY employe.id
ORDER BY montant_total DESC;

-- Question 6 : les personnes qui tirent en moyenne plus de 4 cafés par jour de présence. Quelque chose te surprend ?
-- Observation : il n'y a que Marc Petit qui dépasse 4 cafés par jour, 325 cafés en 36 jours de présence.
SELECT employe.nom, employe.prenom, COUNT(DISTINCT transaction_cafe.id) AS nb_cafes, COUNT(DISTINCT badgeage.horodatage::date) AS jours_presence
FROM employe
JOIN transaction_cafe ON transaction_cafe.employe_id = employe.id
JOIN badgeage ON badgeage.employe_id = employe.id
GROUP BY employe.id
HAVING COUNT(DISTINCT transaction_cafe.id) > 4 * COUNT(DISTINCT badgeage.horodatage::date);

-- Question 7 : pour la personne repérée en 6, à quelles heures tire-t-elle ses cafés ? Toutes les boissons sont-elles pour elle ?
-- Observation : les cafés de Marc Petit sont tirés tous les jours et à presque toutes les heures de la journée. Impossible que Marc ait bu tout ça seul.
SELECT EXTRACT(HOUR FROM horodatage) AS heure, boisson, COUNT(*) AS nb_cafes
FROM transaction_cafe
WHERE employe_id = 3
GROUP BY heure, boisson
ORDER BY heure, boisson;

-- PHASE 2

-- Question 8 : tous les badgeages effectués après 21h, triés par date. Observe les sens : des sorties tardives, c'est normal. Et le reste ?
-- Observation : l'employée 15 qui rentre par la porte arrière le 16, 17 et 18 juin 2026. Bizarre.
SELECT *
FROM badgeage
WHERE horodatage::time > '21:00'
ORDER BY horodatage;

-- Question 9 : isole les entrées après 21h. Qui ? Quelle porte ? Quelles dates ?
-- Observation : Nadia Benali par la porte arrière, le 16/06, le 17/06 et le 18/06. Suspecte.
SELECT employe.nom, employe.prenom, badgeage.porte, badgeage.horodatage::date AS jour
FROM badgeage
JOIN employe ON employe.id = badgeage.employe_id
WHERE badgeage.sens = 'entree' AND badgeage.horodatage::time > '21:00'
ORDER BY badgeage.horodatage;

-- Question 10 : cette personne était-elle censée être là ? Croise avec la table conge : liste les badgeages effectués par un·e employé·e pendant l'un de ses congés.
-- Observation : les 3 entrées de Nadia Benali ont lieu pendant son congé payé. C'est la seule personne dans ce cas.
SELECT employe.nom, employe.prenom, conge.type, conge.date_debut, conge.date_fin, badgeage.horodatage, badgeage.sens, badgeage.porte
FROM badgeage
JOIN conge ON conge.employe_id = badgeage.employe_id
JOIN employe ON employe.id = badgeage.employe_id
WHERE badgeage.horodatage::date BETWEEN conge.date_debut AND conge.date_fin
ORDER BY badgeage.horodatage;

-- Question 11 : le badge a aussi servi à la machine à café ces soirs-là. Prouve-le.
-- Observation : le badge a tiré 2 cafés chaque soir.
SELECT employe.nom, employe.prenom, badgeage.horodatage AS entree, transaction_cafe.horodatage AS heure_cafe
FROM badgeage
JOIN employe ON employe.id = badgeage.employe_id
JOIN transaction_cafe ON transaction_cafe.employe_id = badgeage.employe_id
WHERE transaction_cafe.horodatage::date = badgeage.horodatage::date AND badgeage.sens = 'entree' AND badgeage.horodatage::time > '21:00'
ORDER BY badgeage.horodatage;

-- Question 12 : qui était physiquement présent·e ces soirs-là ? Le badge de la porte peut s'emprunter… mais on vient en voiture avec son propre badge de parking. Croise les accès parking avec les horaires des badgeages suspects.
-- Observation : Julien est le seul à avoir un accès parking ces soirs là. Les horaires correspondent aux horaires de badgeage suspects.
SELECT employe.nom, employe.prenom, acces_parking.horodatage, acces_parking.sens
FROM badgeage
JOIN acces_parking ON acces_parking.horodatage::date = badgeage.horodatage::date
JOIN employe ON employe.id = acces_parking.employe_id
WHERE badgeage.sens = 'entree' AND badgeage.horodatage::time > '21:00' AND acces_parking.horodatage::time > '21:00'
ORDER BY acces_parking.horodatage;

-- Question 13 : vérifie ton hypothèse : la personne suspectée a-t-elle badgé à une porte avec son propre badge ces soirs-là ? Que faisait-elle les jours en question (ses badgeages en journée) ?
-- Observation : Julien n'a aucun badgeage le soir du 16 au 18 juin. En journée, ses badgeages sont normaux. Il entre le matin, pause midi puis il sort en fin d'après-midi.
SELECT horodatage::date AS jour, horodatage::time AS heure, sens, porte
FROM badgeage
WHERE employe_id = 16 AND horodatage::date BETWEEN '2026-06-16' AND '2026-06-18'
ORDER BY horodatage;