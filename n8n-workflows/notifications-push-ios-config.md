# Configuration des Notifications Push iOS pour N8N

## 📱 Vue d'ensemble

Ce guide vous montre comment configurer les notifications push pour iOS dans votre workflow n8n afin que l'Agent Secrétaire puisse envoyer des notifications en temps réel aux clients sur leur iPhone/iPad.

## 🎯 Types de Notifications Supportées

1. **Confirmation d'estimation** - Envoyée immédiatement après réception d'une demande d'estimation
2. **Confirmation de réservation** - Envoyée après création d'une réservation
3. **Rappel de déménagement** - Envoyée 24h avant le déménagement
4. **Mise à jour de statut** - Envoyée lors de changements importants
5. **Message de l'équipe** - Envoyée par l'équipe de déménagement

## 🔧 Prérequis

### 1. Firebase Cloud Messaging (Recommandé)

Firebase est la solution la plus simple pour envoyer des notifications push iOS depuis n8n.

**Étapes:**
1. Créer un projet sur [Firebase Console](https://console.firebase.google.com/)
2. Ajouter une app iOS au projet
3. Télécharger le fichier `GoogleService-Info.plist`
4. Configurer APNs (Apple Push Notification service)
5. Récupérer la clé serveur Firebase

### 2. Apple Push Notification Service (APNs)

Configuration requise:
- Compte Apple Developer
- Certificat APNs (.p12 ou .p8)
- Bundle ID de l'application iOS

## 📦 Ajout de Nœuds de Notifications dans N8N

### 1. Installer le package Firebase Admin (si nécessaire)

Dans votre serveur n8n, installez les dépendances:

```bash
npm install firebase-admin
```

### 2. Créer les Credentials Firebase dans N8N

1. Dans n8n, aller à **Settings → Credentials**
2. Cliquer sur **New Credential**
3. Choisir **HTTP Header Auth** ou **Generic Credential**
4. Configurer avec votre clé serveur Firebase:
   - **Name**: `firebase-fcm-credentials`
   - **Header Name**: `Authorization`
   - **Header Value**: `key=VOTRE_CLE_SERVEUR_FIREBASE`

### 3. Configuration du Nœud HTTP Request pour FCM

Ajouter un nœud **HTTP Request** configuré pour Firebase Cloud Messaging:

```json
{
  "parameters": {
    "url": "https://fcm.googleapis.com/fcm/send",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {
          "name": "Content-Type",
          "value": "application/json"
        }
      ]
    },
    "sendBody": true,
    "bodyParameters": {
      "parameters": []
    },
    "jsonBody": true,
    "body": "={{ JSON.stringify({\n  \"to\": $('Extraction Données Client').item.json.deviceToken,\n  \"notification\": {\n    \"title\": \"✅ Estimation reçue\",\n    \"body\": $('Parse Réponse IA').item.json.reponse_client,\n    \"sound\": \"default\",\n    \"badge\": 1\n  },\n  \"data\": {\n    \"type\": \"estimation\",\n    \"reference\": $('Parse Réponse IA').item.json.intention + '-' + Date.now(),\n    \"estimation_min\": $('Parse Réponse IA').item.json.estimation_prix_min,\n    \"estimation_max\": $('Parse Réponse IA').item.json.estimation_prix_max\n  },\n  \"priority\": \"high\"\n}) }}",
    "options": {}
  },
  "id": "fcm-send-notification",
  "name": "FCM - Envoyer Notification iOS",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.1,
  "position": [1790, 100],
  "credentials": {
    "httpHeaderAuth": {
      "id": "firebase-fcm-credentials",
      "name": "Firebase FCM"
    }
  }
}
```

## 📋 Modification du Workflow Existant

### Étape 1: Ajouter l'extraction du Device Token

Modifier le nœud **Extraction Données Client** pour inclure le deviceToken:

```json
{
  "parameters": {
    "assignments": {
      "assignments": [
        {
          "id": "extract-data",
          "name": "message",
          "value": "={{ $json.body.message || $json.query.message || '' }}",
          "type": "string"
        },
        {
          "id": "extract-phone",
          "name": "telephone",
          "value": "={{ $json.body.phone || $json.query.phone || '' }}",
          "type": "string"
        },
        {
          "id": "extract-email",
          "name": "email",
          "value": "={{ $json.body.email || $json.query.email || '' }}",
          "type": "string"
        },
        {
          "id": "extract-nom",
          "name": "nom_client",
          "value": "={{ $json.body.name || $json.query.name || '' }}",
          "type": "string"
        },
        {
          "id": "extract-device-token",
          "name": "deviceToken",
          "value": "={{ $json.body.deviceToken || $json.query.deviceToken || '' }}",
          "type": "string"
        },
        {
          "id": "timestamp",
          "name": "timestamp",
          "value": "={{ $now }}",
          "type": "string"
        }
      ]
    }
  }
}
```

### Étape 2: Créer un Nœud de Vérification du Device Token

Ajouter un nœud **IF** pour vérifier si un deviceToken est présent:

```json
{
  "parameters": {
    "conditions": {
      "options": {
        "caseSensitive": true,
        "leftValue": "",
        "typeValidation": "strict"
      },
      "conditions": [
        {
          "id": "check-device-token",
          "leftValue": "={{ $('Extraction Données Client').item.json.deviceToken }}",
          "rightValue": "",
          "operator": {
            "type": "string",
            "operation": "notEquals"
          }
        }
      ],
      "combinator": "and"
    }
  },
  "id": "check-device-token",
  "name": "Vérifier Device Token",
  "type": "n8n-nodes-base.if",
  "typeVersion": 2,
  "position": [1570, 150]
}
```

### Étape 3: Ajouter les Nœuds de Notifications

#### A. Notification d'Estimation

```json
{
  "parameters": {
    "url": "https://fcm.googleapis.com/fcm/send",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendBody": true,
    "bodyParameters": {},
    "jsonBody": true,
    "body": "={{ JSON.stringify({\n  to: $('Extraction Données Client').item.json.deviceToken,\n  notification: {\n    title: '✅ Estimation reçue',\n    body: 'Votre estimation: ' + $('Parse Réponse IA').item.json.estimation_prix_min + '$ - ' + $('Parse Réponse IA').item.json.estimation_prix_max + '$',\n    sound: 'default',\n    badge: 1,\n    icon: 'ic_notification',\n    color: '#0066cc'\n  },\n  data: {\n    type: 'estimation',\n    reference: $('Parse Réponse IA').item.json.intention + '-' + Date.now(),\n    estimation_min: String($('Parse Réponse IA').item.json.estimation_prix_min),\n    estimation_max: String($('Parse Réponse IA').item.json.estimation_prix_max),\n    click_action: 'OPEN_ESTIMATION_SCREEN'\n  },\n  priority: 'high',\n  content_available: true\n}) }}"
  },
  "id": "notif-estimation",
  "name": "Notification - Estimation",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.1,
  "position": [1790, 100]
}
```

#### B. Notification de Réservation

```json
{
  "parameters": {
    "url": "https://fcm.googleapis.com/fcm/send",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendBody": true,
    "bodyParameters": {},
    "jsonBody": true,
    "body": "={{ JSON.stringify({\n  to: $('Extraction Données Client').item.json.deviceToken,\n  notification: {\n    title: '📅 Réservation confirmée',\n    body: 'Votre déménagement est prévu le ' + $('Parse Réponse IA').item.json.informations_extraites.date_demenagement + ' à ' + $('JS - Analyser Disponibilité').item.json.creneaux_disponibles[0].heure,\n    sound: 'default',\n    badge: 1\n  },\n  data: {\n    type: 'reservation',\n    date: $('Parse Réponse IA').item.json.informations_extraites.date_demenagement,\n    heure: $('JS - Analyser Disponibilité').item.json.creneaux_disponibles[0].heure,\n    click_action: 'OPEN_RESERVATION_SCREEN'\n  },\n  priority: 'high'\n}) }}"
  },
  "id": "notif-reservation",
  "name": "Notification - Réservation",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.1,
  "position": [2230, 350]
}
```

#### C. Notification d'Urgence

```json
{
  "parameters": {
    "url": "https://fcm.googleapis.com/fcm/send",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendBody": true,
    "bodyParameters": {},
    "jsonBody": true,
    "body": "={{ JSON.stringify({\n  to: $('Extraction Données Client').item.json.deviceToken,\n  notification: {\n    title: '🚨 Demande urgente reçue',\n    body: 'Notre équipe a été alertée et vous contactera dans les plus brefs délais',\n    sound: 'default',\n    badge: 1\n  },\n  data: {\n    type: 'urgence',\n    reference: 'URGENCE-' + Date.now(),\n    priority: 'urgent',\n    click_action: 'OPEN_CHAT_SCREEN'\n  },\n  priority: 'high'\n}) }}"
  },
  "id": "notif-urgence",
  "name": "Notification - Urgence",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.1,
  "position": [1790, 700]
}
```

## 🔄 Workflow de Rappel Automatique

### Créer un Cron Job pour les Rappels 24h avant

```json
{
  "parameters": {
    "rule": {
      "interval": [
        {
          "field": "cronExpression",
          "expression": "0 9 * * *"
        }
      ]
    }
  },
  "id": "cron-rappel-demenagement",
  "name": "Cron - Rappel Déménagement (9h)",
  "type": "n8n-nodes-base.scheduleTrigger",
  "typeVersion": 1.2,
  "position": [250, 900]
}
```

### Requête pour trouver les déménagements de demain

```json
{
  "parameters": {
    "operation": "executeQuery",
    "query": "SELECT \n  r.id,\n  r.nom_client,\n  r.date_demenagement,\n  r.heure_debut,\n  r.adresse_origine,\n  r.adresse_destination,\n  r.donnees_json->>'deviceToken' as device_token\nFROM reservations r\nWHERE r.date_demenagement = CURRENT_DATE + INTERVAL '1 day'\n  AND r.statut = 'confirmée'\n  AND r.donnees_json->>'deviceToken' IS NOT NULL;",
    "options": {}
  },
  "id": "db-reservations-demain",
  "name": "DB - Réservations de Demain",
  "type": "n8n-nodes-base.postgres",
  "typeVersion": 2.4,
  "position": [470, 900]
}
```

### Envoyer les notifications de rappel

```json
{
  "parameters": {
    "url": "https://fcm.googleapis.com/fcm/send",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendBody": true,
    "bodyParameters": {},
    "jsonBody": true,
    "body": "={{ JSON.stringify({\n  to: $json.device_token,\n  notification: {\n    title: '⏰ Rappel: Déménagement demain',\n    body: 'Votre déménagement est prévu demain à ' + $json.heure_debut + '. Préparez vos affaires!',\n    sound: 'default',\n    badge: 1\n  },\n  data: {\n    type: 'reminder',\n    reservation_id: String($json.id),\n    date: $json.date_demenagement,\n    heure: $json.heure_debut,\n    origine: $json.adresse_origine,\n    destination: $json.adresse_destination,\n    click_action: 'OPEN_RESERVATION_DETAIL'\n  },\n  priority: 'high'\n}) }}"
  },
  "id": "notif-rappel",
  "name": "Notification - Rappel 24h",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.1,
  "position": [690, 900]
}
```

## 💾 Sauvegarde des Device Tokens

### Créer une table pour les tokens

```sql
-- Ajouter à database-schema.sql

CREATE TABLE device_tokens (
    id SERIAL PRIMARY KEY,
    device_token VARCHAR(255) UNIQUE NOT NULL,
    user_email VARCHAR(255),
    user_phone VARCHAR(50),
    platform VARCHAR(20) DEFAULT 'iOS',
    device_model VARCHAR(100),
    os_version VARCHAR(20),
    app_version VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    last_used TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_email_device UNIQUE (user_email, device_token)
);

CREATE INDEX idx_device_tokens_email ON device_tokens(user_email);
CREATE INDEX idx_device_tokens_active ON device_tokens(is_active);
```

### Endpoint pour enregistrer les tokens

Créer un nouveau webhook pour l'enregistrement des tokens:

```json
{
  "parameters": {
    "httpMethod": "POST",
    "path": "register-device",
    "responseMode": "responseNode",
    "options": {}
  },
  "id": "webhook-register-device",
  "name": "Webhook - Register Device",
  "type": "n8n-nodes-base.webhook",
  "typeVersion": 1,
  "position": [250, 1100],
  "webhookId": "register-device-token"
}
```

### Sauvegarder le token dans la base de données

```json
{
  "parameters": {
    "operation": "insert",
    "table": "device_tokens",
    "columns": {
      "mappingMode": "defineBelow",
      "value": {
        "device_token": "={{ $json.body.deviceToken }}",
        "user_email": "={{ $json.body.email || null }}",
        "user_phone": "={{ $json.body.phone || null }}",
        "platform": "={{ $json.body.platform || 'iOS' }}",
        "device_model": "={{ $json.body.deviceInfo?.model || null }}",
        "os_version": "={{ $json.body.deviceInfo?.systemVersion || null }}",
        "app_version": "={{ $json.body.appVersion || null }}",
        "is_active": true,
        "last_used": "={{ $now }}",
        "date_created": "={{ $now }}"
      }
    },
    "options": {
      "onConflict": "updateOnConflict",
      "conflictColumns": "device_token"
    }
  },
  "id": "db-save-device-token",
  "name": "DB - Save Device Token",
  "type": "n8n-nodes-base.postgres",
  "typeVersion": 2.4,
  "position": [470, 1100]
}
```

## 🧪 Test des Notifications

### Test avec cURL

```bash
# Test d'envoi de notification
curl -X POST https://votre-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "phone": "+15141234567",
    "message": "Test d'\''estimation",
    "deviceToken": "VOTRE_TOKEN_FCM_ICI",
    "platform": "iOS"
  }'
```

### Test avec Firebase Console

1. Aller sur [Firebase Console](https://console.firebase.google.com/)
2. Sélectionner votre projet
3. Aller dans **Cloud Messaging**
4. Cliquer sur **Send your first message**
5. Tester avec votre device token

## 📊 Monitoring des Notifications

### Ajouter un suivi dans la base de données

```sql
CREATE TABLE notification_logs (
    id SERIAL PRIMARY KEY,
    device_token VARCHAR(255),
    notification_type VARCHAR(50),
    title VARCHAR(255),
    body TEXT,
    data JSONB,
    status VARCHAR(20),
    error_message TEXT,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_notif_logs_token ON notification_logs(device_token);
CREATE INDEX idx_notif_logs_type ON notification_logs(notification_type);
CREATE INDEX idx_notif_logs_date ON notification_logs(sent_at);
```

### Nœud pour logger les notifications

```json
{
  "parameters": {
    "operation": "insert",
    "table": "notification_logs",
    "columns": {
      "mappingMode": "defineBelow",
      "value": {
        "device_token": "={{ $('Extraction Données Client').item.json.deviceToken }}",
        "notification_type": "estimation",
        "title": "✅ Estimation reçue",
        "body": "={{ $('Parse Réponse IA').item.json.reponse_client }}",
        "data": "={{ JSON.stringify($('Parse Réponse IA').item.json) }}",
        "status": "sent",
        "sent_at": "={{ $now }}"
      }
    }
  },
  "id": "db-log-notification",
  "name": "DB - Log Notification",
  "type": "n8n-nodes-base.postgres",
  "typeVersion": 2.4,
  "position": [2010, 150]
}
```

## 🔒 Sécurité

### Bonnes pratiques

1. **Validation des tokens**: Vérifier que le token est valide avant d'envoyer
2. **Rate limiting**: Limiter le nombre de notifications par utilisateur
3. **Expiration des tokens**: Nettoyer les tokens inactifs après 90 jours
4. **Chiffrement**: Stocker les tokens de manière sécurisée
5. **Permissions**: Respecter les préférences de notification de l'utilisateur

### Script de nettoyage des tokens inactifs

```sql
-- À exécuter périodiquement (cron job quotidien)
UPDATE device_tokens
SET is_active = false
WHERE last_used < NOW() - INTERVAL '90 days'
  AND is_active = true;
```

## 📱 Test sur Appareil iOS

### Checklist de test

- [ ] L'app reçoit les notifications en premier plan
- [ ] L'app reçoit les notifications en arrière-plan
- [ ] L'app reçoit les notifications quand elle est fermée
- [ ] Les notifications affichent le bon contenu
- [ ] Le tap sur la notification ouvre le bon écran
- [ ] Le badge est mis à jour correctement
- [ ] Le son de notification fonctionne
- [ ] Les notifications groupées fonctionnent

### Commandes de test

```bash
# Test d'estimation
curl -X POST https://votre-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test iOS",
    "email": "test@example.com",
    "phone": "+15141234567",
    "message": "Je veux une estimation pour déménager le 15 juin",
    "deviceToken": "VOTRE_TOKEN_REEL_ICI"
  }'
```

## 🎯 Résumé

Avec cette configuration, votre workflow n8n peut maintenant:

✅ Envoyer des notifications push iOS via Firebase
✅ Enregistrer et gérer les device tokens
✅ Envoyer différents types de notifications (estimation, réservation, rappel, urgence)
✅ Logger toutes les notifications envoyées
✅ Envoyer des rappels automatiques 24h avant les déménagements

## 📚 Ressources

- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [Apple Push Notifications](https://developer.apple.com/documentation/usernotifications)
- [N8N HTTP Request Node](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.httprequest/)

---

**Configuration réussie! 🎉**
