-- ================================================
-- Schéma de Base de Données pour Agent Secrétaire
-- Compagnie de Déménagement - Québec
-- ================================================

-- Créer la base de données (si nécessaire)
-- CREATE DATABASE demenagement_db;
-- \c demenagement_db

-- Extensions PostgreSQL utiles
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- Pour recherche full-text

-- ================================================
-- TABLE: demandes_estimation
-- Stocke toutes les demandes d'estimation de prix
-- ================================================
CREATE TABLE IF NOT EXISTS demandes_estimation (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE,

    -- Informations client
    nom_client VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    telephone VARCHAR(50),

    -- Détails de la demande
    message_original TEXT NOT NULL,
    intention VARCHAR(50) NOT NULL,
    langue VARCHAR(5) DEFAULT 'fr', -- fr, en

    -- Informations de déménagement
    date_demenagement DATE,
    heure_souhaitee TIME,
    adresse_origine TEXT,
    adresse_destination TEXT,
    ville_origine VARCHAR(100),
    ville_destination VARCHAR(100),
    code_postal_origine VARCHAR(10),
    code_postal_destination VARCHAR(10),

    -- Détails du logement
    type_logement_origine VARCHAR(50), -- appartement, maison, condo, bureau
    type_logement_destination VARCHAR(50),
    nombre_pieces INTEGER,
    nombre_chambres INTEGER,
    superficie_pieds_carres INTEGER,
    etages_origine INTEGER,
    etages_destination INTEGER,
    ascenseur_origine BOOLEAN DEFAULT FALSE,
    ascenseur_destination BOOLEAN DEFAULT FALSE,

    -- Items spéciaux
    items_speciaux JSONB, -- [{type: "piano", poids: 300}, ...]
    emballage_requis BOOLEAN DEFAULT FALSE,
    deballage_requis BOOLEAN DEFAULT FALSE,
    entreposage_requis BOOLEAN DEFAULT FALSE,
    entreposage_duree_jours INTEGER,

    -- Estimation de volume et prix
    estimation_volume VARCHAR(20), -- petit, moyen, grand, tres_grand
    estimation_poids_kg INTEGER,
    estimation_nb_boites INTEGER,
    distance_km DECIMAL(10,2),
    duree_estimee_heures DECIMAL(5,2),
    estimation_min DECIMAL(10,2),
    estimation_max DECIMAL(10,2),
    estimation_finale DECIMAL(10,2),

    -- Métadonnées
    priorite VARCHAR(20) DEFAULT 'normale', -- basse, normale, haute, urgente
    statut VARCHAR(50) DEFAULT 'nouveau', -- nouveau, en_cours, traite, convertie, annulee
    source VARCHAR(50) DEFAULT 'webhook', -- webhook, telephone, email, chat, formulaire

    -- Suivi et conversion
    convertie_en_reservation BOOLEAN DEFAULT FALSE,
    reservation_id INTEGER, -- FK vers reservations

    -- Dates de suivi
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_premier_contact TIMESTAMP,
    date_dernier_contact TIMESTAMP,
    date_conversion TIMESTAMP,

    -- Données brutes JSON (backup)
    donnees_json JSONB,

    -- Informations additionnelles
    notes_internes TEXT,
    agent_assigne VARCHAR(100),
    rappel_requis BOOLEAN DEFAULT FALSE,
    rappel_date TIMESTAMP,

    CONSTRAINT fk_reservation FOREIGN KEY (reservation_id)
        REFERENCES reservations(id) ON DELETE SET NULL
);

-- ================================================
-- TABLE: reservations
-- Stocke toutes les réservations confirmées
-- ================================================
CREATE TABLE IF NOT EXISTS reservations (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
    numero_reservation VARCHAR(50) UNIQUE, -- DEM-2025-001234

    -- Informations client
    nom_client VARCHAR(255) NOT NULL,
    prenom_client VARCHAR(255),
    email VARCHAR(255) NOT NULL,
    telephone VARCHAR(50) NOT NULL,
    telephone_alternatif VARCHAR(50),
    langue_preference VARCHAR(5) DEFAULT 'fr',

    -- Détails du déménagement
    date_demenagement DATE NOT NULL,
    heure_debut TIME NOT NULL,
    heure_fin TIME,
    duree_estimee_heures DECIMAL(5,2),

    -- Adresses complètes
    adresse_origine TEXT NOT NULL,
    ville_origine VARCHAR(100) NOT NULL,
    province_origine VARCHAR(50) DEFAULT 'QC',
    code_postal_origine VARCHAR(10) NOT NULL,
    instructions_origine TEXT, -- code d'accès, parking, etc.

    adresse_destination TEXT NOT NULL,
    ville_destination VARCHAR(100) NOT NULL,
    province_destination VARCHAR(50) DEFAULT 'QC',
    code_postal_destination VARCHAR(10) NOT NULL,
    instructions_destination TEXT,

    -- Détails techniques
    type_logement_origine VARCHAR(50),
    type_logement_destination VARCHAR(50),
    etages_origine INTEGER DEFAULT 0,
    etages_destination INTEGER DEFAULT 0,
    ascenseur_origine BOOLEAN DEFAULT FALSE,
    ascenseur_destination BOOLEAN DEFAULT FALSE,
    acces_difficile_origine BOOLEAN DEFAULT FALSE,
    acces_difficile_destination BOOLEAN DEFAULT FALSE,

    -- Services
    emballage BOOLEAN DEFAULT FALSE,
    deballage BOOLEAN DEFAULT FALSE,
    demontage_meubles BOOLEAN DEFAULT FALSE,
    remontage_meubles BOOLEAN DEFAULT FALSE,
    nettoyage_ancien_logement BOOLEAN DEFAULT FALSE,
    entreposage BOOLEAN DEFAULT FALSE,
    entreposage_duree_jours INTEGER,

    -- Items spéciaux et inventaire
    items_speciaux JSONB,
    inventaire_complet JSONB,
    nombre_boites_estimees INTEGER,
    volume_m3_estime DECIMAL(10,2),

    -- Équipe et ressources
    nombre_demenageurs INTEGER DEFAULT 2,
    demenageurs_assignes JSONB, -- [{nom: "Pierre", id: 123}, ...]
    camion_type VARCHAR(50), -- 14_pieds, 20_pieds, 24_pieds, 53_pieds
    camion_numero VARCHAR(20),
    materiel_requis JSONB, -- diables, sangles, couvertures, etc.

    -- Tarification
    tarif_horaire DECIMAL(10,2),
    estimation_min DECIMAL(10,2) NOT NULL,
    estimation_max DECIMAL(10,2) NOT NULL,
    prix_final DECIMAL(10,2),
    supplement_hiver DECIMAL(10,2) DEFAULT 0,
    supplement_items_speciaux DECIMAL(10,2) DEFAULT 0,
    supplement_acces_difficile DECIMAL(10,2) DEFAULT 0,
    supplement_autres DECIMAL(10,2) DEFAULT 0,
    taxes DECIMAL(10,2),
    total_avec_taxes DECIMAL(10,2),

    -- Paiement
    depot_requis DECIMAL(10,2),
    depot_paye BOOLEAN DEFAULT FALSE,
    depot_date_paiement TIMESTAMP,
    mode_paiement VARCHAR(50), -- comptant, carte, virement, cheque
    paiement_complet BOOLEAN DEFAULT FALSE,

    -- Statut et suivi
    statut VARCHAR(50) DEFAULT 'en_attente_confirmation',
    -- en_attente_confirmation, confirmee, en_preparation, en_cours,
    -- completee, annulee, reportee
    priorite VARCHAR(20) DEFAULT 'normale',

    -- Confirmations
    confirmation_client BOOLEAN DEFAULT FALSE,
    confirmation_client_date TIMESTAMP,
    rappel_24h_envoye BOOLEAN DEFAULT FALSE,
    rappel_24h_date TIMESTAMP,
    rappel_2h_envoye BOOLEAN DEFAULT FALSE,

    -- Événements liés
    google_calendar_event_id VARCHAR(255),
    demande_estimation_id INTEGER,

    -- Dates importantes
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_confirmation TIMESTAMP,
    date_annulation TIMESTAMP,
    date_completion TIMESTAMP,

    -- Satisfaction et suivi post-déménagement
    sondage_envoye BOOLEAN DEFAULT FALSE,
    sondage_complete BOOLEAN DEFAULT FALSE,
    note_satisfaction INTEGER CHECK (note_satisfaction >= 1 AND note_satisfaction <= 5),
    commentaire_client TEXT,

    -- Données additionnelles
    donnees_json JSONB,
    notes_internes TEXT,
    problemes_rencontres TEXT,
    photos_urls JSONB, -- URLs des photos avant/après

    -- Facturation
    facture_numero VARCHAR(50),
    facture_envoyee BOOLEAN DEFAULT FALSE,
    facture_payee BOOLEAN DEFAULT FALSE,

    CONSTRAINT unique_time_slot UNIQUE (date_demenagement, heure_debut),
    CONSTRAINT fk_demande_estimation FOREIGN KEY (demande_estimation_id)
        REFERENCES demandes_estimation(id) ON DELETE SET NULL
);

-- ================================================
-- TABLE: interactions_client
-- Log de toutes les interactions avec les clients
-- ================================================
CREATE TABLE IF NOT EXISTS interactions_client (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE,

    -- Identification client
    nom_client VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    client_id INTEGER, -- Si système de clients existe

    -- Type d'interaction
    type_interaction VARCHAR(50) NOT NULL,
    -- ESTIMATION, RESERVATION, QUESTION_GENERALE, MODIFICATION,
    -- ANNULATION, SUIVI, URGENCE, RECLAMATION
    canal VARCHAR(50) DEFAULT 'webhook', -- webhook, telephone, email, chat, sms

    -- Contenu
    message_client TEXT NOT NULL,
    reponse_agent TEXT,
    agent_type VARCHAR(50) DEFAULT 'ia', -- ia, humain
    agent_nom VARCHAR(100),

    -- Métadonnées
    langue VARCHAR(5) DEFAULT 'fr',
    intention_detectee VARCHAR(50),
    sentiment VARCHAR(20), -- positif, neutre, negatif
    urgence BOOLEAN DEFAULT FALSE,

    -- Durée et résolution
    duree_secondes INTEGER,
    resolu BOOLEAN DEFAULT TRUE,
    satisfaction_reponse INTEGER CHECK (satisfaction_reponse >= 1 AND satisfaction_reponse <= 5),

    -- Liens vers autres entités
    demande_estimation_id INTEGER,
    reservation_id INTEGER,

    -- Dates
    date_interaction TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_resolution TIMESTAMP,

    -- Statut
    statut VARCHAR(50) DEFAULT 'traite', -- nouveau, en_cours, traite, escalade

    -- Données brutes
    donnees_json JSONB,

    -- Suivi
    suivi_requis BOOLEAN DEFAULT FALSE,
    suivi_date TIMESTAMP,
    suivi_complete BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_interaction_demande FOREIGN KEY (demande_estimation_id)
        REFERENCES demandes_estimation(id) ON DELETE SET NULL,
    CONSTRAINT fk_interaction_reservation FOREIGN KEY (reservation_id)
        REFERENCES reservations(id) ON DELETE SET NULL
);

-- ================================================
-- TABLE: clients
-- Registre des clients (optionnel, pour CRM)
-- ================================================
CREATE TABLE IF NOT EXISTS clients (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE,

    -- Informations personnelles
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255),
    email VARCHAR(255) UNIQUE NOT NULL,
    telephone VARCHAR(50) NOT NULL,
    telephone_alternatif VARCHAR(50),

    -- Préférences
    langue_preference VARCHAR(5) DEFAULT 'fr',
    mode_communication_prefere VARCHAR(50), -- email, sms, telephone

    -- Adresse principale
    adresse TEXT,
    ville VARCHAR(100),
    province VARCHAR(50) DEFAULT 'QC',
    code_postal VARCHAR(10),

    -- Type de client
    type_client VARCHAR(50) DEFAULT 'particulier', -- particulier, entreprise
    nom_entreprise VARCHAR(255),

    -- Statistiques
    nombre_demenagements INTEGER DEFAULT 0,
    valeur_totale_demenagements DECIMAL(12,2) DEFAULT 0,
    date_premier_demenagement DATE,
    date_dernier_demenagement DATE,

    -- Fidélité
    client_fidele BOOLEAN DEFAULT FALSE,
    rabais_fidelite_pourcent DECIMAL(5,2) DEFAULT 0,
    points_fidelite INTEGER DEFAULT 0,

    -- Satisfaction
    note_moyenne_satisfaction DECIMAL(3,2),
    nombre_evaluations INTEGER DEFAULT 0,

    -- Marketing
    accepte_marketing BOOLEAN DEFAULT TRUE,
    source_acquisition VARCHAR(100), -- google, facebook, referral, etc.
    code_referral VARCHAR(50),

    -- Dates
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    derniere_interaction TIMESTAMP,

    -- Notes
    notes_internes TEXT,
    tags JSONB, -- ["vip", "problematique", etc.]

    -- Statut
    actif BOOLEAN DEFAULT TRUE,
    bloque BOOLEAN DEFAULT FALSE,
    raison_blocage TEXT
);

-- ================================================
-- TABLE: calendrier_disponibilites
-- Gestion des disponibilités pour planification
-- ================================================
CREATE TABLE IF NOT EXISTS calendrier_disponibilites (
    id SERIAL PRIMARY KEY,

    -- Date et plage horaire
    date_jour DATE NOT NULL,
    heure_debut TIME NOT NULL,
    heure_fin TIME NOT NULL,

    -- Capacité
    nombre_equipes_disponibles INTEGER DEFAULT 1,
    nombre_equipes_reservees INTEGER DEFAULT 0,

    -- Type de disponibilité
    type_blocage VARCHAR(50), -- NULL si disponible, sinon: conge, ferie, maintenance
    raison_blocage TEXT,

    -- Zones géographiques
    zone_service VARCHAR(100), -- montreal, quebec, gatineau, etc.

    -- Statut
    disponible BOOLEAN DEFAULT TRUE,

    CONSTRAINT unique_time_slot_calen UNIQUE (date_jour, heure_debut, zone_service)
);

-- ================================================
-- TABLE: tarifs
-- Grille tarifaire dynamique
-- ================================================
CREATE TABLE IF NOT EXISTS tarifs (
    id SERIAL PRIMARY KEY,

    -- Type de service
    type_service VARCHAR(100) NOT NULL,
    -- demenagement_residentiel, demenagement_commercial, livraison, entreposage

    -- Tarification
    tarif_base DECIMAL(10,2) NOT NULL,
    unite VARCHAR(20) NOT NULL, -- heure, km, mois, forfait

    -- Conditions d'application
    saison VARCHAR(20), -- NULL, hiver, ete
    jour_semaine VARCHAR(20), -- NULL, semaine, weekend
    zone_geographique VARCHAR(100),
    distance_min_km INTEGER,
    distance_max_km INTEGER,

    -- Modificateurs
    multiplicateur DECIMAL(5,2) DEFAULT 1.0,
    supplement_fixe DECIMAL(10,2) DEFAULT 0,

    -- Validité
    date_debut DATE NOT NULL,
    date_fin DATE,
    actif BOOLEAN DEFAULT TRUE,

    -- Description
    nom_tarif VARCHAR(255),
    description TEXT,

    CONSTRAINT check_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
);

-- ================================================
-- TABLE: supplements
-- Suppléments et frais additionnels
-- ================================================
CREATE TABLE IF NOT EXISTS supplements (
    id SERIAL PRIMARY KEY,

    -- Type de supplément
    code VARCHAR(50) UNIQUE NOT NULL, -- PIANO, ESCALIERS, HIVER, etc.
    nom VARCHAR(255) NOT NULL,
    description TEXT,

    -- Montant
    type_montant VARCHAR(20) NOT NULL, -- fixe, pourcentage, par_unite
    montant DECIMAL(10,2) NOT NULL,
    unite VARCHAR(50), -- NULL, etage, km, kg, etc.

    -- Application
    categorie VARCHAR(50), -- item_special, acces, saison, service
    obligatoire BOOLEAN DEFAULT FALSE,

    -- Validité
    actif BOOLEAN DEFAULT TRUE,
    date_debut DATE,
    date_fin DATE
);

-- ================================================
-- INDEXES pour performance
-- ================================================

-- Index sur demandes_estimation
CREATE INDEX idx_demandes_date ON demandes_estimation(date_demenagement);
CREATE INDEX idx_demandes_statut ON demandes_estimation(statut);
CREATE INDEX idx_demandes_priorite ON demandes_estimation(priorite);
CREATE INDEX idx_demandes_email ON demandes_estimation(email);
CREATE INDEX idx_demandes_telephone ON demandes_estimation(telephone);
CREATE INDEX idx_demandes_creation ON demandes_estimation(date_creation);
CREATE INDEX idx_demandes_ville_origine ON demandes_estimation(ville_origine);
CREATE INDEX idx_demandes_ville_destination ON demandes_estimation(ville_destination);

-- Index JSONB pour recherche dans items_speciaux
CREATE INDEX idx_demandes_items_gin ON demandes_estimation USING gin(items_speciaux);
CREATE INDEX idx_demandes_donnees_gin ON demandes_estimation USING gin(donnees_json);

-- Index sur reservations
CREATE INDEX idx_reservations_date ON reservations(date_demenagement);
CREATE INDEX idx_reservations_statut ON reservations(statut);
CREATE INDEX idx_reservations_email ON reservations(email);
CREATE INDEX idx_reservations_telephone ON reservations(telephone);
CREATE INDEX idx_reservations_numero ON reservations(numero_reservation);
CREATE INDEX idx_reservations_creation ON reservations(date_creation);
CREATE INDEX idx_reservations_ville_origine ON reservations(ville_origine);
CREATE INDEX idx_reservations_ville_destination ON reservations(ville_destination);

-- Index sur interactions_client
CREATE INDEX idx_interactions_date ON interactions_client(date_interaction);
CREATE INDEX idx_interactions_email ON interactions_client(email);
CREATE INDEX idx_interactions_type ON interactions_client(type_interaction);
CREATE INDEX idx_interactions_statut ON interactions_client(statut);
CREATE INDEX idx_interactions_canal ON interactions_client(canal);

-- Index sur clients
CREATE INDEX idx_clients_email ON clients(email);
CREATE INDEX idx_clients_telephone ON clients(telephone);
CREATE INDEX idx_clients_nom ON clients(nom);
CREATE INDEX idx_clients_type ON clients(type_client);
CREATE INDEX idx_clients_actif ON clients(actif);

-- Index sur calendrier_disponibilites
CREATE INDEX idx_calendrier_date ON calendrier_disponibilites(date_jour);
CREATE INDEX idx_calendrier_disponible ON calendrier_disponibilites(disponible);
CREATE INDEX idx_calendrier_zone ON calendrier_disponibilites(zone_service);

-- Index sur tarifs
CREATE INDEX idx_tarifs_type ON tarifs(type_service);
CREATE INDEX idx_tarifs_actif ON tarifs(actif);
CREATE INDEX idx_tarifs_dates ON tarifs(date_debut, date_fin);

-- Index sur supplements
CREATE INDEX idx_supplements_code ON supplements(code);
CREATE INDEX idx_supplements_actif ON supplements(actif);
CREATE INDEX idx_supplements_categorie ON supplements(categorie);

-- Index full-text search (nécessite pg_trgm)
CREATE INDEX idx_demandes_message_trgm ON demandes_estimation USING gin(message_original gin_trgm_ops);
CREATE INDEX idx_interactions_message_trgm ON interactions_client USING gin(message_client gin_trgm_ops);

-- ================================================
-- VUES pour rapports et analytics
-- ================================================

-- Vue: Statistiques quotidiennes
CREATE OR REPLACE VIEW stats_quotidiennes AS
SELECT
    DATE(date_creation) as date_jour,
    COUNT(*) as total_demandes,
    COUNT(CASE WHEN intention = 'ESTIMATION' THEN 1 END) as estimations,
    COUNT(CASE WHEN intention = 'RESERVATION' THEN 1 END) as reservations,
    COUNT(CASE WHEN intention = 'QUESTION_GENERALE' THEN 1 END) as questions,
    COUNT(CASE WHEN priorite = 'urgente' THEN 1 END) as urgences,
    COUNT(CASE WHEN convertie_en_reservation THEN 1 END) as conversions,
    ROUND(AVG(estimation_min), 2) as estimation_moyenne_min,
    ROUND(AVG(estimation_max), 2) as estimation_moyenne_max,
    SUM(estimation_min) as revenus_potentiels_min,
    SUM(estimation_max) as revenus_potentiels_max
FROM demandes_estimation
GROUP BY DATE(date_creation)
ORDER BY date_jour DESC;

-- Vue: Taux de conversion
CREATE OR REPLACE VIEW taux_conversion AS
SELECT
    DATE_TRUNC('month', date_creation) as mois,
    COUNT(*) as total_demandes,
    COUNT(CASE WHEN convertie_en_reservation THEN 1 END) as conversions,
    ROUND(100.0 * COUNT(CASE WHEN convertie_en_reservation THEN 1 END) / NULLIF(COUNT(*), 0), 2) as taux_conversion_pourcent
FROM demandes_estimation
WHERE intention IN ('ESTIMATION', 'RESERVATION')
GROUP BY DATE_TRUNC('month', date_creation)
ORDER BY mois DESC;

-- Vue: Revenus mensuels
CREATE OR REPLACE VIEW revenus_mensuels AS
SELECT
    DATE_TRUNC('month', date_demenagement) as mois,
    COUNT(*) as nombre_demenagements,
    SUM(prix_final) as revenus_total,
    AVG(prix_final) as revenu_moyen,
    SUM(CASE WHEN statut = 'completee' THEN prix_final ELSE 0 END) as revenus_confirmes
FROM reservations
WHERE statut IN ('confirmee', 'en_cours', 'completee')
GROUP BY DATE_TRUNC('month', date_demenagement)
ORDER BY mois DESC;

-- Vue: Performance de l'agent IA
CREATE OR REPLACE VIEW performance_agent_ia AS
SELECT
    DATE(date_interaction) as date_jour,
    type_interaction,
    COUNT(*) as nombre_interactions,
    AVG(duree_secondes) as duree_moyenne_secondes,
    COUNT(CASE WHEN resolu THEN 1 END) as resolutions,
    ROUND(100.0 * COUNT(CASE WHEN resolu THEN 1 END) / NULLIF(COUNT(*), 0), 2) as taux_resolution_pourcent,
    AVG(satisfaction_reponse) as satisfaction_moyenne
FROM interactions_client
WHERE agent_type = 'ia'
GROUP BY DATE(date_interaction), type_interaction
ORDER BY date_jour DESC, nombre_interactions DESC;

-- Vue: Clients actifs
CREATE OR REPLACE VIEW clients_actifs AS
SELECT
    c.*,
    COUNT(r.id) as nombre_reservations_actives,
    MAX(r.date_demenagement) as prochain_demenagement
FROM clients c
LEFT JOIN reservations r ON c.email = r.email AND r.statut IN ('confirmee', 'en_attente_confirmation')
WHERE c.actif = TRUE
GROUP BY c.id;

-- ================================================
-- FONCTIONS utiles
-- ================================================

-- Fonction: Générer numéro de réservation unique
CREATE OR REPLACE FUNCTION generer_numero_reservation()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numero_reservation := 'DEM-' || TO_CHAR(NOW(), 'YYYY') || '-' || LPAD(NEW.id::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger: Auto-génération numéro de réservation
CREATE TRIGGER trigger_generer_numero_reservation
AFTER INSERT ON reservations
FOR EACH ROW
EXECUTE FUNCTION generer_numero_reservation();

-- Fonction: Mettre à jour date_modification automatiquement
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.date_modification = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers: Auto-update date_modification
CREATE TRIGGER update_demandes_modtime
BEFORE UPDATE ON demandes_estimation
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_reservations_modtime
BEFORE UPDATE ON reservations
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_clients_modtime
BEFORE UPDATE ON clients
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

-- Fonction: Calculer distance approximative entre deux codes postaux
-- Note: Nécessite extension postgis pour calculs précis
CREATE OR REPLACE FUNCTION calculer_distance_approx(
    code_postal_1 VARCHAR(10),
    code_postal_2 VARCHAR(10)
)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    distance DECIMAL(10,2);
BEGIN
    -- Simplification: Utiliser lookup table ou API externe
    -- Pour l'instant, retourne 50km par défaut
    -- À implémenter avec vraie logique de calcul
    distance := 50.0;
    RETURN distance;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- DONNÉES INITIALES (exemples)
-- ================================================

-- Insérer tarifs de base
INSERT INTO tarifs (type_service, tarif_base, unite, nom_tarif, description, date_debut, actif) VALUES
('demenagement_residentiel', 95.00, 'heure', 'Tarif résidentiel standard', 'Déménagement résidentiel avec 2 déménageurs', '2025-01-01', TRUE),
('demenagement_residentiel_3', 125.00, 'heure', 'Tarif résidentiel 3 déménageurs', 'Déménagement résidentiel avec 3 déménageurs', '2025-01-01', TRUE),
('livraison_locale', 75.00, 'heure', 'Livraison locale', 'Livraison dans le Grand Montréal', '2025-01-01', TRUE),
('demenagement_longue_distance', 2.50, 'km', 'Tarif longue distance', 'Tarif au kilomètre pour longue distance', '2025-01-01', TRUE),
('entreposage', 150.00, 'mois', 'Entreposage 10x10', 'Unité de 10x10 pieds', '2025-01-01', TRUE);

-- Insérer suppléments standards
INSERT INTO supplements (code, nom, description, type_montant, montant, unite, categorie, actif) VALUES
('HIVER', 'Supplément hiver', 'Supplément pour déménagement en période hivernale (nov-mars)', 'pourcentage', 15.00, NULL, 'saison', TRUE),
('PIANO_STD', 'Piano standard', 'Transport d''un piano droit standard', 'fixe', 150.00, NULL, 'item_special', TRUE),
('PIANO_QUEUE', 'Piano à queue', 'Transport d''un piano à queue', 'fixe', 300.00, NULL, 'item_special', TRUE),
('COFFRE_FORT', 'Coffre-fort', 'Déplacement d''un coffre-fort', 'fixe', 200.00, NULL, 'item_special', TRUE),
('ETAGE_SANS_ASC', 'Étage sans ascenseur', 'Par étage sans ascenseur', 'par_unite', 25.00, 'etage', 'acces', TRUE),
('EMBALLAGE', 'Service d''emballage', 'Emballage professionnel complet', 'fixe', 350.00, NULL, 'service', FALSE),
('DEBALLAGE', 'Service de déballage', 'Déballage et installation', 'fixe', 200.00, NULL, 'service', FALSE);

-- Insérer disponibilités types (à personnaliser)
-- Générer disponibilités pour les 30 prochains jours, 8h-18h
DO $$
DECLARE
    jour DATE;
    heure_courante TIME;
BEGIN
    FOR jour IN SELECT generate_series(CURRENT_DATE, CURRENT_DATE + INTERVAL '30 days', '1 day')::DATE
    LOOP
        -- Ne pas inclure les dimanches (optionnel)
        IF EXTRACT(DOW FROM jour) != 0 THEN
            FOR heure_courante IN SELECT generate_series(TIME '08:00', TIME '16:00', INTERVAL '2 hours')::TIME
            LOOP
                INSERT INTO calendrier_disponibilites (date_jour, heure_debut, heure_fin, nombre_equipes_disponibles, zone_service)
                VALUES (jour, heure_courante, heure_courante + INTERVAL '4 hours', 3, 'montreal')
                ON CONFLICT DO NOTHING;
            END LOOP;
        END IF;
    END LOOP;
END $$;

-- ================================================
-- REQUÊTES UTILES pour administration
-- ================================================

-- Voir les demandes non traitées
-- SELECT * FROM demandes_estimation WHERE statut = 'nouveau' ORDER BY priorite DESC, date_creation ASC;

-- Voir les réservations du jour
-- SELECT * FROM reservations WHERE date_demenagement = CURRENT_DATE ORDER BY heure_debut;

-- Voir les créneaux disponibles pour une date
-- SELECT * FROM calendrier_disponibilites WHERE date_jour = '2025-12-15' AND disponible = TRUE;

-- Statistiques du mois en cours
-- SELECT * FROM stats_quotidiennes WHERE date_jour >= DATE_TRUNC('month', CURRENT_DATE);

-- Top clients par valeur
-- SELECT nom, prenom, email, nombre_demenagements, valeur_totale_demenagements
-- FROM clients
-- WHERE actif = TRUE
-- ORDER BY valeur_totale_demenagements DESC
-- LIMIT 10;

-- ================================================
-- PERMISSIONS (ajuster selon vos besoins)
-- ================================================

-- Créer un utilisateur pour N8N
-- CREATE USER n8n_user WITH PASSWORD 'votre_mot_de_passe_securise';

-- Accorder les permissions
-- GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO n8n_user;
-- GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO n8n_user;
-- GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO n8n_user;

-- Pour les futures tables
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO n8n_user;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO n8n_user;

-- ================================================
-- MAINTENANCE
-- ================================================

-- Fonction: Archiver les anciennes demandes (>90 jours)
CREATE OR REPLACE FUNCTION archiver_anciennes_demandes()
RETURNS INTEGER AS $$
DECLARE
    nb_archives INTEGER;
BEGIN
    -- Créer table d'archives si n'existe pas
    CREATE TABLE IF NOT EXISTS demandes_estimation_archives (LIKE demandes_estimation INCLUDING ALL);

    -- Déplacer vers archives
    WITH moved AS (
        DELETE FROM demandes_estimation
        WHERE date_creation < NOW() - INTERVAL '90 days'
        AND statut IN ('traite', 'annulee')
        AND NOT convertie_en_reservation
        RETURNING *
    )
    INSERT INTO demandes_estimation_archives SELECT * FROM moved;

    GET DIAGNOSTICS nb_archives = ROW_COUNT;
    RETURN nb_archives;
END;
$$ LANGUAGE plpgsql;

-- Exécuter l'archivage manuellement ou via CRON
-- SELECT archiver_anciennes_demandes();

-- ================================================
-- FIN DU SCHÉMA
-- ================================================

-- Afficher résumé des tables créées
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
