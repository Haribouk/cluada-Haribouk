CREATE TYPE motif_visite AS ENUM ('reunion', 'entretien', 'livraison', 'autre');

CREATE TABLE visiteur (
    id INTEGER PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    societe VARCHAR(50) NOT NULL
);

CREATE TABLE recevoir (
    id INTEGER PRIMARY KEY,
    visiteur_id INTEGER NOT NULL REFERENCES visiteur(id),
    employe_id INTEGER NOT NULL REFERENCES employe(id),
    date_visite DATE NOT NULL,
    motif motif_visite NOT NULL
);