# Agent IA Administratif pour Compagnie de Déménagement/Livraison

## Vue d'ensemble

L'Agent Administratif IA est un assistant intelligent spécialement conçu pour gérer les tâches administratives d'une compagnie de déménagement et de livraison. Il utilise l'intelligence artificielle pour automatiser et simplifier la gestion quotidienne.

## Fonctionnalités

### 📅 Planification des Rendez-vous (AppointmentScheduler)

Gestion complète des rendez-vous de déménagement et de livraison.

**Capacités:**
- Planifier de nouveaux rendez-vous
- Consulter les rendez-vous existants
- Annuler des rendez-vous
- Vérifier la disponibilité des créneaux horaires

**Exemples d'utilisation:**
```
"Planifier un rendez-vous pour Jean Dupont le 15 décembre 2025 à 10h00 pour un déménagement local au 123 rue Principale"

"Afficher tous les rendez-vous pour le 20 décembre 2025"

"Vérifier la disponibilité pour le 18 décembre 2025"

"Annuler le rendez-vous numéro 5"
```

### 💰 Calculateur de Devis (QuoteCalculator)

Calcule automatiquement des devis détaillés pour les services de déménagement.

**Paramètres de calcul:**
- Distance (km)
- Volume (m³)
- Type de service (local/longue distance/express)
- Services additionnels (emballage, entreposage, assemblage, assurance, etc.)
- Nombre d'étages
- Articles lourds

**Exemples d'utilisation:**
```
"Calculer un devis pour un déménagement local de 30 km avec 15 m³ d'articles"

"Combien coûterait un déménagement express de 50 km avec services d'emballage et d'assurance?"

"Devis pour déménagement longue distance de 200 km, 25 m³, 3 étages, avec articles lourds"
```

**Tarification:**
- Service local: 80$ base + 1.50$/km
- Longue distance: 150$ base + 2.00$/km
- Express: 200$ base + 3.00$/km
- Volume: 25$/m³
- Étages: 30$ par étage
- Articles lourds: 100$
- Services additionnels: varie selon le service

### 👥 Base de Données Clients (CustomerDatabase)

Gestion centralisée des informations clients.

**Fonctionnalités:**
- Ajouter de nouveaux clients
- Mettre à jour les informations
- Rechercher des clients
- Consulter les détails complets
- Lister tous les clients

**Exemples d'utilisation:**
```
"Ajouter un nouveau client: Marie Martin, téléphone 555-1234, email marie@email.com, adresse 456 rue des Fleurs"

"Rechercher le client Martin"

"Mettre à jour l'adresse email du client numéro 2 à nouveau@email.com"

"Afficher tous les clients actifs"
```

### 📦 Suivi d'Inventaire (InventoryTracker)

Gestion de l'inventaire des véhicules, équipements et fournitures.

**Types d'articles:**
- Véhicules (camions de déménagement)
- Équipement (diables, couvertures, sangles)
- Fournitures (boîtes, ruban adhésif)

**Fonctionnalités:**
- Ajouter des articles
- Mettre à jour le statut
- Vérifier la disponibilité
- Enregistrer la maintenance
- Consulter l'historique

**Exemples d'utilisation:**
```
"Ajouter un camion de déménagement, plaque ABC-123, capacité 20 m³"

"Vérifier les véhicules disponibles"

"Mettre à jour le statut du véhicule 1 en maintenance"

"Ajouter un enregistrement de maintenance pour le véhicule 2: changement d'huile, coût 150$"

"Lister tout l'inventaire"
```

### 🧾 Générateur de Factures (InvoiceGenerator)

Création et gestion de factures professionnelles.

**Fonctionnalités:**
- Créer des factures détaillées
- Consulter les factures
- Marquer comme payées
- Lister les factures (en attente/payées/en retard)

**Exemples d'utilisation:**
```
"Créer une facture pour Jean Dupont, service de déménagement 500$, emballage 150$"

"Afficher la facture numéro 1000"

"Marquer la facture 1000 comme payée par carte de crédit"

"Lister toutes les factures en attente"
```

**Format de facture:**
- Numéro de facture unique
- Détails du client
- Articles détaillés avec quantités et prix
- Sous-total, taxes (13%), et total
- Termes de paiement
- Date d'échéance

## Installation et Configuration

### Prérequis

```bash
# Installer les dépendances
pip install -r requirements.txt
pip install -e .
```

### Variables d'environnement requises

```bash
# Clé API OpenAI pour l'agent IA
export OPENAI_API_KEY='votre-clé-api'
```

## Utilisation

### Démarrer l'agent administratif

```bash
python run_admin_agent.py
```

### Exemples de requêtes complètes

**Scénario 1: Nouveau client et rendez-vous**
```
"J'ai un nouveau client nommé Pierre Leblanc, téléphone 555-9876, qui veut déménager.
Ajoute-le à la base de données et planifie un rendez-vous pour le 20 décembre 2025 à 14h00
pour un déménagement local au 789 avenue des Érables."
```

**Scénario 2: Devis et facture**
```
"Calcule un devis pour un déménagement de 40 km avec 18 m³, 2 étages, avec services
d'emballage et d'assurance. Ensuite, crée une facture pour ce service pour le client
Marie Martin."
```

**Scénario 3: Gestion de flotte**
```
"Vérifie quels véhicules sont disponibles. Ensuite, mets à jour le véhicule 1 en statut
'in_use' et ajoute un enregistrement de maintenance pour le véhicule 2."
```

## Structure des Outils

### Format JSON pour les outils

Tous les outils acceptent des entrées au format JSON. Voici les formats détaillés:

#### AppointmentScheduler
```json
{
  "action": "schedule",
  "customer_name": "Jean Dupont",
  "date": "2025-12-15",
  "time": "10:00",
  "service_type": "Déménagement local",
  "address": "123 rue Principale",
  "phone": "555-1234",
  "notes": "Appartement 3 pièces"
}
```

#### QuoteCalculator
```json
{
  "distance_km": 30,
  "volume_m3": 15,
  "service_type": "local",
  "additional_services": ["packing", "insurance"],
  "floors": 2,
  "heavy_items": false
}
```

#### CustomerDatabase
```json
{
  "action": "add",
  "name": "Marie Martin",
  "email": "marie@email.com",
  "phone": "555-1234",
  "address": "456 rue des Fleurs",
  "notes": "Client régulier"
}
```

#### InventoryTracker
```json
{
  "action": "add",
  "item_type": "vehicle",
  "name": "Camion 20m³",
  "license_plate": "ABC-123",
  "capacity_m3": 20,
  "status": "available"
}
```

#### InvoiceGenerator
```json
{
  "action": "create",
  "customer_name": "Jean Dupont",
  "customer_address": "123 rue Principale",
  "customer_email": "jean@email.com",
  "line_items": [
    {
      "description": "Service de déménagement",
      "quantity": 1,
      "unit_price": 500.00
    },
    {
      "description": "Emballage",
      "quantity": 1,
      "unit_price": 150.00
    }
  ],
  "payment_terms": "Net 30"
}
```

## Architecture

```
llm_agents/
├── __init__.py
├── agent.py                          # Logique principale de l'agent
├── llm.py                            # Interface LLM
└── tools/
    ├── base.py                       # Interface de base pour les outils
    ├── appointment_scheduler.py      # 📅 Gestion des rendez-vous
    ├── quote_calculator.py           # 💰 Calculateur de devis
    ├── customer_database.py          # 👥 Base de données clients
    ├── inventory_tracker.py          # 📦 Suivi d'inventaire
    └── invoice_generator.py          # 🧾 Générateur de factures

run_admin_agent.py                    # Script de démarrage
```

## Fonctionnement de l'Agent

L'agent fonctionne selon une boucle **Pensée → Action → Observation**:

1. **Pensée**: L'agent analyse la requête de l'utilisateur
2. **Action**: L'agent décide quel outil utiliser et avec quels paramètres
3. **Observation**: L'agent reçoit le résultat de l'outil
4. **Répétition**: Le processus se répète jusqu'à obtenir la réponse finale

### Exemple de flux de travail

```
Utilisateur: "Planifie un rendez-vous pour Jean Dupont le 15 décembre à 10h"

Agent:
  Pensée: Je dois utiliser l'outil AppointmentScheduler
  Action: AppointmentScheduler
  Entrée: {"action": "schedule", "customer_name": "Jean Dupont", ...}
  Observation: "Rendez-vous planifié avec succès! ID: 1"
  Pensée: J'ai maintenant la réponse finale
  Réponse finale: "Le rendez-vous a été planifié avec succès pour Jean Dupont..."
```

## Personnalisation

### Ajouter un nouveau service au calculateur de devis

Éditez `llm_agents/tools/quote_calculator.py`:

```python
ADDITIONAL_SERVICES = {
    'packing': 150.0,
    'unpacking': 100.0,
    'your_new_service': 200.0,  # Ajoutez votre service ici
}
```

### Modifier les tarifs

Éditez les constantes dans `quote_calculator.py`:

```python
BASE_RATES = {
    'local': 80.0,
    'longdistance': 150.0,
    'express': 200.0
}
```

### Ajuster les heures d'ouverture

Dans `appointment_scheduler.py`:

```python
# Heures de bureau: 8h à 18h
business_hours = [f"{h:02d}:00" for h in range(8, 18)]
```

## Limitations Actuelles

- **Stockage en mémoire**: Toutes les données sont stockées en mémoire et seront perdues à la fermeture
- **Pas de persistance**: Pour une utilisation en production, intégrez une base de données (SQLite, PostgreSQL)
- **Pas d'authentification**: Aucun système de connexion utilisateur
- **Pas de notifications**: Aucun système d'envoi d'emails ou de SMS

## Évolutions Futures Suggérées

1. **Persistance des données**:
   - Intégration avec SQLite ou PostgreSQL
   - Sauvegarde automatique

2. **Notifications**:
   - Rappels de rendez-vous par email/SMS
   - Alertes de factures en retard
   - Notifications de maintenance

3. **Intégration calendrier**:
   - Synchronisation avec Google Calendar
   - Export iCal

4. **Rapports et analyses**:
   - Statistiques de revenus
   - Rapport de performance
   - Analyse des clients

5. **Interface web**:
   - Dashboard administratif
   - Portail client
   - Suivi en temps réel

## Support et Contribution

Pour toute question ou suggestion d'amélioration, n'hésitez pas à contribuer au projet!

## Licence

Ce projet utilise la même licence que le projet parent LLM Agents.

---

**Dernière mise à jour**: Novembre 2025
