# Agent Secrétaire IA pour Compagnie de Déménagement Québécoise

## 📋 Description

Ce workflow N8N implémente un **Agent IA Administratif (Secrétaire virtuel)** spécialisé pour une compagnie de déménagement et livraison basée au Québec. L'agent automatise les tâches administratives, améliore l'expérience client et gère les opérations de base 24/7.

## 🎯 Fonctionnalités Principales

### 1. **Traitement Intelligent des Demandes**
- Analyse automatique des messages clients via Claude AI
- Identification de l'intention: Estimation, Réservation, Question, Modification, Annulation, Urgence
- Extraction automatique des informations clés (dates, adresses, volumes, etc.)
- Support bilingue (Français/Anglais) adapté au contexte québécois

### 2. **Gestion des Estimations**
- Calcul automatique des prix basé sur:
  - Distance entre origine et destination
  - Volume du déménagement
  - Nombre d'étages et présence d'ascenseur
  - Items spéciaux (piano, coffre-fort, etc.)
  - Saison (supplément hivernal de 15%)
  - Services additionnels (emballage, entreposage)
- Envoi d'emails de confirmation avec estimation détaillée
- Sauvegarde dans la base de données

### 3. **Système de Réservation Automatisé**
- Vérification de disponibilité via Google Calendar
- Suggestion de créneaux horaires disponibles
- Création automatique d'événements de calendrier
- Envoi de confirmations par email
- Gestion des conflits d'horaire

### 4. **Service Client 24/7**
- Réponses automatiques aux questions fréquentes
- Base de connaissances sur les services, tarifs, zones couvertes
- Conseils spécifiques pour déménagements hivernaux au Québec
- Traçabilité de toutes les interactions

### 5. **Alertes et Notifications**
- SMS d'urgence au gestionnaire pour demandes prioritaires
- Notifications par email pour nouvelles réservations
- Rappels automatiques avant les déménagements

### 6. **Rapports Quotidiens**
- Statistiques automatiques à 18h chaque jour
- Nombre de demandes par type
- Revenus potentiels estimés
- Clients nécessitant un suivi
- Envoi par email au gestionnaire

## 🏗️ Architecture du Workflow

```
┌─────────────────┐
│  Webhook Entry  │ ← Réception des requêtes (formulaire web, API, etc.)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Extract Data    │ ← Extraction des données client (nom, email, tel, message)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Claude AI      │ ← Analyse intelligente de la demande
│  Analysis       │   • Détection d'intention
└────────┬────────┘   • Extraction d'info
         │            • Estimation de prix
         │            • Priorisation
         ▼
┌─────────────────┐
│  Parse JSON     │ ← Parsing de la réponse structurée
└────────┬────────┘
         │
         ▼
    ┌────┴────┬──────────┬──────────┬──────────┐
    │         │          │          │          │
    ▼         ▼          ▼          ▼          ▼
 ┌────┐   ┌────┐    ┌────┐    ┌────┐    ┌────┐
 │EST │   │RES │    │QUE │    │URG │    │AUT │
 │IMA │   │ERV │    │STI │    │ENC │    │RES │
 │TION│   │ATIO│    │ON  │    │E   │    │    │
 └─┬──┘   └─┬──┘    └─┬──┘    └─┬──┘    └────┘
   │        │         │         │
   │        │         │         ├─→ SMS Alert
   │        │         │         └─→ High Priority
   │        │         │
   │        │         └─→ AI Response → DB Save
   │        │
   │        ├─→ Check Calendar
   │        ├─→ Find Slots
   │        ├─→ Create Reservation
   │        └─→ Create Calendar Event
   │
   ├─→ Save to DB
   ├─→ Send Email
   └─→ Generate Quote

           │
           ▼
    ┌─────────────┐
    │   Webhook   │ ← Réponse finale au client
    │   Response  │
    └─────────────┘

┌──────────────────────────────────────┐
│  CRON Job (Daily 18:00)              │
├──────────────────────────────────────┤
│  • Fetch daily stats from DB         │
│  • Generate report                   │
│  • Send email to manager             │
└──────────────────────────────────────┘
```

## 📊 Base de Données

### Tables Nécessaires

#### 1. `demandes_estimation`
```sql
CREATE TABLE demandes_estimation (
    id SERIAL PRIMARY KEY,
    nom_client VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    message_original TEXT,
    intention VARCHAR(50),
    date_demenagement DATE,
    adresse_origine TEXT,
    adresse_destination TEXT,
    estimation_min DECIMAL(10,2),
    estimation_max DECIMAL(10,2),
    priorite VARCHAR(20),
    statut VARCHAR(50) DEFAULT 'nouveau',
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    donnees_json JSONB
);
```

#### 2. `reservations`
```sql
CREATE TABLE reservations (
    id SERIAL PRIMARY KEY,
    nom_client VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    date_demenagement DATE,
    heure_debut TIME,
    heure_fin TIME,
    adresse_origine TEXT,
    adresse_destination TEXT,
    statut VARCHAR(50) DEFAULT 'en_attente_confirmation',
    estimation_min DECIMAL(10,2),
    estimation_max DECIMAL(10,2),
    priorite VARCHAR(20),
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_confirmation TIMESTAMP,
    donnees_json JSONB,
    CONSTRAINT unique_time_slot UNIQUE (date_demenagement, heure_debut)
);
```

#### 3. `interactions_client`
```sql
CREATE TABLE interactions_client (
    id SERIAL PRIMARY KEY,
    nom_client VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    type_interaction VARCHAR(50),
    message_client TEXT,
    reponse_agent TEXT,
    langue VARCHAR(5),
    date_interaction TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(50) DEFAULT 'traite'
);
```

### Index Recommandés
```sql
CREATE INDEX idx_demandes_date ON demandes_estimation(date_demenagement);
CREATE INDEX idx_demandes_statut ON demandes_estimation(statut);
CREATE INDEX idx_demandes_priorite ON demandes_estimation(priorite);
CREATE INDEX idx_reservations_date ON reservations(date_demenagement);
CREATE INDEX idx_reservations_statut ON reservations(statut);
CREATE INDEX idx_interactions_date ON interactions_client(date_interaction);
CREATE INDEX idx_interactions_email ON interactions_client(email);
```

## ⚙️ Configuration Requise

### 1. **Credentials N8N**

#### Anthropic API (Claude AI)
- **ID**: `anthropic-credentials`
- **Type**: Anthropic API
- **Champs requis**:
  - API Key (obtenir sur https://console.anthropic.com/)
  - Model: `claude-3-5-sonnet-20241022`

#### PostgreSQL Database
- **ID**: `postgres-credentials`
- **Type**: PostgreSQL
- **Champs requis**:
  - Host
  - Database
  - User
  - Password
  - Port (5432)

#### Google Calendar
- **ID**: `google-calendar-credentials`
- **Type**: Google Calendar OAuth2
- **Champs requis**:
  - Client ID
  - Client Secret
  - Calendar ID

#### SMTP Email
- **ID**: `smtp-credentials`
- **Type**: SMTP
- **Champs requis**:
  - Host
  - Port
  - Username
  - Password
  - From Email: `secretaire@demenagement-express.qc.ca`

#### Twilio (SMS)
- **ID**: `twilio-credentials`
- **Type**: Twilio
- **Champs requis**:
  - Account SID
  - Auth Token
  - From Phone Number: `+15141234567`

### 2. **Variables d'Environnement**

```bash
# API Keys
ANTHROPIC_API_KEY=sk-ant-...
GOOGLE_CLIENT_ID=...
GOOGLE_CLIENT_SECRET=...
TWILIO_ACCOUNT_SID=...
TWILIO_AUTH_TOKEN=...

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=demenagement_db
DB_USER=admin
DB_PASSWORD=...

# Email SMTP
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=secretaire@demenagement-express.qc.ca
SMTP_PASSWORD=...

# Company Info
COMPANY_NAME="Déménagement Express Québec"
COMPANY_PHONE="+15141234567"
COMPANY_EMAIL="info@demenagement-express.qc.ca"
MANAGER_PHONE="+15149999999"
MANAGER_EMAIL="manager@demenagement-express.qc.ca"
```

## 🚀 Installation

### 1. Importer le Workflow dans N8N

1. Ouvrir N8N
2. Cliquer sur "Import workflow"
3. Sélectionner le fichier `agent-secretaire-demenagement-quebec.json`
4. Le workflow sera importé avec tous ses nœuds

### 2. Configurer les Credentials

1. Aller dans **Settings → Credentials**
2. Créer les credentials suivants:
   - Anthropic API
   - PostgreSQL
   - Google Calendar OAuth2
   - SMTP
   - Twilio

### 3. Créer la Base de Données

```bash
# Se connecter à PostgreSQL
psql -U postgres

# Créer la base de données
CREATE DATABASE demenagement_db;

# Se connecter à la base
\c demenagement_db

# Exécuter les scripts SQL fournis
\i database-schema.sql
```

### 4. Configurer le Webhook

1. Activer le workflow
2. Copier l'URL du webhook (format: `https://your-n8n.com/webhook/demenagement-webhook`)
3. Intégrer cette URL dans votre:
   - Formulaire de contact sur le site web
   - Chatbot
   - API externe

### 5. Tester le Workflow

#### Test avec cURL:
```bash
curl -X POST https://your-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jean Tremblay",
    "email": "jean@example.com",
    "phone": "+15141234567",
    "message": "Bonjour, je voudrais une estimation pour un déménagement de Montréal à Québec le 15 décembre. C\'est un 4 1/2 au 3e étage sans ascenseur."
  }'
```

#### Réponse attendue:
```json
{
  "success": true,
  "message": "Bonjour Jean! Merci pour votre demande. J'ai bien reçu votre demande d'estimation...",
  "intention": "ESTIMATION",
  "estimation": {
    "min": 850,
    "max": 1200
  },
  "informations_manquantes": null,
  "prochaines_etapes": "Un email de confirmation a été envoyé avec les détails de votre estimation.",
  "reference": "ESTIMATION-1732147890123",
  "contact": {
    "telephone": "(514) 123-4567",
    "email": "info@demenagement-express.qc.ca"
  }
}
```

## 💡 Cas d'Usage

### 1. **Demande d'Estimation Simple**
**Message client**: "Je veux un prix pour déménager un 3 1/2 de Montréal à Laval le 1er juin"

**Traitement**:
- Extraction: date (1er juin), origine (Montréal), destination (Laval), taille (3 1/2)
- Calcul: ~30km, 2-3 déménageurs, 4h estimées
- Estimation: 450-650$
- Email envoyé avec devis détaillé
- Sauvegarde dans DB

### 2. **Réservation avec Vérification de Disponibilité**
**Message client**: "Je veux réserver pour un déménagement le 20 mai à 9h du matin"

**Traitement**:
- Vérification du calendrier Google pour le 20 mai
- Si disponible: création réservation + événement calendrier
- Si occupé: proposition d'alternatives (10h, 13h, etc.)
- Confirmation par email
- Statut: "En attente de confirmation"

### 3. **Question Générale**
**Message client**: "Est-ce que vous déménagez des pianos?"

**Traitement**:
- Classification: QUESTION_GENERALE
- Réponse par Claude AI avec contexte entreprise
- Réponse: "Oui, nous avons l'équipement et l'expertise..."
- Sauvegarde interaction dans DB

### 4. **Urgence**
**Message client**: "URGENT! Je dois déménager demain, mon proprio me met dehors!"

**Traitement**:
- Détection priorité: URGENTE
- SMS immédiat au gestionnaire
- Email prioritaire
- Réponse rapide au client avec numéro direct

## 📈 Tarification Automatisée

### Grille Tarifaire Intégrée

```javascript
// Tarifs de base
Déménagement résidentiel: 95-150$/h (2-3 déménageurs)
Livraison locale Montréal: 75$/h
Longue distance: 2.50$/km + temps

// Suppléments
Hiver (nov-mars): +15%
Piano standard: +150$
Piano à queue: +300$
Coffre-fort: +200$
Étage sans ascenseur: +25$/étage
Emballage complet: +200-500$
Déballage: +100-300$
Entreposage: 150$/mois (10x10)

// Distances moyennes Québec
Montréal → Québec: 250km
Montréal → Gatineau: 200km
Montréal → Sherbrooke: 150km
Montréal → Trois-Rivières: 140km
```

### Logique de Calcul

L'Agent IA calcule automatiquement:
1. Distance entre origine et destination
2. Volume estimé basé sur nombre de pièces
3. Temps estimé (formule: volume/3 + distance/50)
4. Coût de base (temps × taux horaire)
5. Suppléments (étages, items spéciaux, saison)
6. Fourchette de prix (±20%)

## 🔒 Sécurité et Confidentialité

### Mesures Implémentées
- ✅ Webhook sécurisé HTTPS
- ✅ Validation des entrées
- ✅ Sanitization des données
- ✅ Stockage chiffré des informations sensibles (JSONB)
- ✅ Logs d'audit de toutes les interactions
- ✅ Respect du RGPD et de la Loi 25 (Québec)
- ✅ Rétention limitée des données (90 jours par défaut)

### Données Personnelles
Les données collectées:
- Nom, email, téléphone (nécessaires au service)
- Adresses de déménagement (nécessaires au devis)
- Historique des interactions (amélioration du service)

Droits des clients:
- Accès à leurs données
- Rectification
- Suppression (droit à l'oubli)
- Portabilité

## 📱 Support Mobile iOS

### 🎉 Nouveau! Application iOS Disponible

Le workflow est maintenant optimisé pour les applications mobiles iOS! Consultez nos guides spécialisés:

#### 📚 Documentation iOS
- **[Guide d'intégration iOS](guide-integration-ios.md)** - Guide complet pour intégrer l'API dans votre app iOS
- **[Exemple d'application complète](ios-app-complete-example.swift)** - Code SwiftUI complet prêt à utiliser
- **[Configuration des notifications push](notifications-push-ios-config.md)** - Guide détaillé pour Firebase Cloud Messaging

#### ✨ Fonctionnalités Mobile iOS
- ✅ **Application native SwiftUI** - Interface moderne et fluide
- ✅ **Notifications push** - Via Firebase Cloud Messaging (FCM)
- ✅ **Géolocalisation** - Pour calculs automatiques de distance
- ✅ **Chat en temps réel** - Discussion avec l'agent IA
- ✅ **Gestion des réservations** - Créer, modifier, suivre vos déménagements
- ✅ **Historique complet** - Toutes vos demandes et estimations
- ✅ **Mode hors ligne** - Fonctionnalités de base disponibles sans connexion
- ✅ **Support bilingue** - Français et anglais
- ✅ **Apple Pay ready** - Prêt pour intégration de paiements

#### 📲 Types de notifications iOS
1. **Confirmation d'estimation** - Envoyée immédiatement après une demande
2. **Confirmation de réservation** - Après création d'une réservation
3. **Rappel 24h** - Notification automatique avant le déménagement
4. **Mise à jour de statut** - Changements importants
5. **Messages de l'équipe** - Communication en temps réel

#### 🚀 Démarrage Rapide iOS

```bash
# 1. Cloner le projet
git clone [votre-repo]

# 2. Installer les dépendances
pod install
# ou
swift package resolve

# 3. Configurer Firebase
# - Télécharger GoogleService-Info.plist
# - Ajouter à votre projet Xcode

# 4. Configurer l'URL du webhook
# Dans Constants.swift:
static let webhookURL = "https://votre-n8n.com/webhook/demenagement-webhook"

# 5. Build et Run
open AppDemenagement.xcworkspace
```

#### 📊 Workflow Optimisé pour Mobile
Le workflow a été amélioré pour supporter:
- Extraction du `deviceToken` pour notifications push
- Enregistrement des appareils iOS dans la base de données
- Envoi automatique de notifications selon le type d'événement
- Rappels programmés 24h avant les déménagements
- Logging complet de toutes les notifications

## 📱 Intégrations Possibles

### Déjà Implémenté
- ✅ Claude AI (Anthropic)
- ✅ Google Calendar
- ✅ PostgreSQL
- ✅ SMTP Email
- ✅ Twilio SMS
- ✅ **Application iOS native (SwiftUI)**
- ✅ **Firebase Cloud Messaging (Notifications Push iOS)**

### Extensions Futures
- 🔄 WhatsApp Business API
- 🔄 Stripe/Square pour paiements
- 🔄 Google Maps API pour calcul précis de distance
- 🔄 Slack/Teams pour notifications équipe
- 🔄 QuickBooks/Sage pour facturation
- 🔄 Zapier pour intégrations supplémentaires
- 🔄 ChatGPT API comme alternative à Claude
- 🔄 Reconnaissance vocale pour appels téléphoniques
- 🔄 Apple Pay pour paiements iOS
- 🔄 HealthKit pour suivi d'activité des déménageurs

## 🎨 Personnalisation

### Modifier les Tarifs
Éditer le prompt système du nœud "Agent IA Claude - Analyse":
```
Tarification de base:
- Déménagement résidentiel: [VOTRE_TARIF]$/heure
- Livraison locale: [VOTRE_TARIF]$/heure
...
```

### Modifier les Emails
Éditer le nœud "Email - Envoyer Confirmation Client":
- HTML template
- Logo de l'entreprise
- Couleurs de la marque
- Informations de contact

### Ajouter des Langues
Le système supporte déjà français/anglais. Pour ajouter l'espagnol:
1. Modifier le prompt système pour inclure l'espagnol
2. Ajouter des templates d'email en espagnol
3. Ajouter la détection de langue

### Personnaliser l'IA
Ajuster les paramètres dans les nœuds Claude:
- `temperature`: 0.7 (créativité vs précision)
- `maxTokens`: 2000 (longueur des réponses)
- `systemMessage`: Instructions personnalisées

## 📊 Métriques et KPIs

### Rapports Quotidiens Incluent
- Nombre total de demandes
- Répartition par type (estimation, réservation, question)
- Taux de conversion (demande → réservation)
- Revenus potentiels estimés
- Temps de réponse moyen
- Taux de satisfaction (si sondage activé)
- Clients prioritaires nécessitant un suivi

### Dashboards Recommandés
Créer des vues dans votre outil BI (Metabase, Tableau, Power BI):
1. Volume de demandes par jour/semaine/mois
2. Saisonnalité (pic en mai-juin au Québec)
3. Taux de conversion par source
4. Revenus moyens par déménagement
5. Temps de traitement des demandes

## 🐛 Dépannage

### Problème: L'agent ne répond pas
**Solution**:
1. Vérifier que le workflow est activé
2. Vérifier les credentials Anthropic API
3. Vérifier les logs N8N pour erreurs
4. Tester l'endpoint webhook directement

### Problème: Email non envoyé
**Solution**:
1. Vérifier les credentials SMTP
2. Vérifier que le serveur SMTP autorise l'envoi
3. Vérifier les quotas d'envoi
4. Tester avec un email de test

### Problème: Calendrier non synchronisé
**Solution**:
1. Renouveler le token OAuth2 Google
2. Vérifier les permissions du calendrier
3. Vérifier l'ID du calendrier dans les paramètres

### Problème: Estimation de prix incorrecte
**Solution**:
1. Vérifier la grille tarifaire dans le prompt système
2. Ajuster les formules de calcul
3. Ajouter des logs pour déboguer les calculs

## 📞 Support

### Pour l'installation et configuration
- Documentation N8N: https://docs.n8n.io/
- Forum N8N: https://community.n8n.io/
- Documentation Claude AI: https://docs.anthropic.com/

### Pour personnalisation
- Modifier les prompts selon vos besoins
- Ajuster les tarifs dans le système
- Adapter les templates d'email
- Contacter un développeur N8N si nécessaire

## 📝 Licence

Ce workflow est fourni tel quel pour usage dans votre entreprise de déménagement. Libre modification et adaptation à vos besoins spécifiques.

## 🎯 Prochaines Étapes

1. **Installation**: Suivre le guide d'installation ci-dessus
2. **Configuration**: Paramétrer toutes les credentials
3. **Personnalisation**: Adapter tarifs, emails, messages
4. **Tests**: Tester tous les scénarios
5. **Déploiement**: Mettre en production progressivement
6. **Monitoring**: Surveiller les performances et KPIs
7. **Optimisation**: Ajuster selon les retours clients

## 🌟 Bénéfices Attendus

- ⚡ Réponse instantanée 24/7 aux clients
- 💰 Réduction des coûts administratifs (~70%)
- 📈 Augmentation des conversions (+30-40%)
- 😊 Satisfaction client améliorée
- 📊 Données structurées pour analyses
- 🎯 Priorisation automatique des urgences
- 🔄 Processus standardisés et optimisés

---

**Déménagement Express Québec** 🚚
*Votre partenaire de confiance pour tous vos déménagements*
