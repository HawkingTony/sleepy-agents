# Exemples d'Utilisation - Agent Secrétaire IA Déménagement

## 📡 Endpoint Webhook

Une fois le workflow activé dans N8N, vous obtiendrez une URL de webhook:
```
https://votre-instance-n8n.com/webhook/demenagement-webhook
```

## 🧪 Tests avec cURL

### 1. Demande d'Estimation Simple

```bash
curl -X POST https://votre-instance-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jean Tremblay",
    "email": "jean.tremblay@example.com",
    "phone": "+15141234567",
    "message": "Bonjour, je voudrais une estimation pour un déménagement de Montréal à Québec le 15 décembre. C'\''est un 4 1/2 au 3e étage sans ascenseur."
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "message": "Bonjour Jean! Merci pour votre demande. J'ai bien analysé vos besoins pour votre déménagement de Montréal vers Québec. Voici ce que j'ai compris...",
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

### 2. Réservation avec Date et Heure

```bash
curl -X POST https://votre-instance-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Marie Gagnon",
    "email": "marie.gagnon@example.com",
    "phone": "+15149876543",
    "message": "Je veux réserver un déménagement pour le 25 mai 2025 à 9h du matin. C'\''est un déménagement local à Laval, du 123 rue Principale au 456 boulevard Central. Appartement 2 chambres, 2e étage avec ascenseur."
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "message": "Parfait Marie! J'ai vérifié notre calendrier et nous avons de la disponibilité le 25 mai 2025. J'ai créé une réservation provisoire pour vous...",
  "intention": "RESERVATION",
  "estimation": {
    "min": 450,
    "max": 650
  },
  "informations_manquantes": null,
  "prochaines_etapes": "Votre réservation a été créée. Un membre de notre équipe vous contactera sous peu pour confirmer.",
  "reference": "RESERVATION-1732147890456",
  "contact": {
    "telephone": "(514) 123-4567",
    "email": "info@demenagement-express.qc.ca"
  }
}
```

### 3. Question Générale

```bash
curl -X POST https://votre-instance-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Pierre Dubois",
    "email": "pierre@example.com",
    "phone": "+15147778888",
    "message": "Est-ce que vous déménagez des pianos? Combien ça coûte?"
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "message": "Oui Pierre, nous déménageons des pianos! Nous avons l'équipement spécialisé et des déménageurs expérimentés pour transporter vos instruments en toute sécurité. Pour un piano droit standard, le supplément est de 150$. Pour un piano à queue, c'est 300$. Ce prix inclut l'emballage professionnel, les sangles spéciales et l'assurance additionnelle.",
  "intention": "QUESTION_GENERALE",
  "estimation": null,
  "informations_manquantes": null,
  "prochaines_etapes": "Merci pour votre message. Notre équipe traitera votre demande dans les plus brefs délais.",
  "reference": "QUESTION_GENERALE-1732147890789",
  "contact": {
    "telephone": "(514) 123-4567",
    "email": "info@demenagement-express.qc.ca"
  }
}
```

### 4. Demande Urgente

```bash
curl -X POST https://votre-instance-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Sophie Martin",
    "email": "sophie@example.com",
    "phone": "+15145556666",
    "message": "URGENT! Je dois déménager demain avant 17h, mon propriétaire me met dehors! Aidez-moi SVP!"
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "message": "Sophie, j'ai bien reçu votre demande urgente et je comprends la situation délicate. Notre gestionnaire a été alerté immédiatement et va vous contacter dans les prochaines minutes au +15145556666 pour organiser votre déménagement d'urgence...",
  "intention": "URGENCE",
  "estimation": null,
  "informations_manquantes": "Adresses exactes, volume à déménager",
  "prochaines_etapes": "Merci pour votre message. Notre équipe traitera votre demande dans les plus brefs délais.",
  "reference": "URGENCE-1732147891012",
  "contact": {
    "telephone": "(514) 123-4567",
    "email": "info@demenagement-express.qc.ca"
  }
}
```

### 5. Message Bilingue (Anglais)

```bash
curl -X POST https://votre-instance-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Smith",
    "email": "john.smith@example.com",
    "phone": "+15142223333",
    "message": "Hi, I need a quote for moving from Montreal to Ottawa on June 10th. It'\''s a 3-bedroom house with a garage full of boxes."
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "message": "Hello John! Thank you for your request. I've analyzed your moving needs from Montreal to Ottawa. This is a long-distance move of approximately 200km...",
  "intention": "ESTIMATION",
  "estimation": {
    "min": 1200,
    "max": 1800
  },
  "informations_manquantes": "Number of floors, special items",
  "prochaines_etapes": "A confirmation email has been sent with your detailed quote.",
  "reference": "ESTIMATION-1732147891345",
  "contact": {
    "telephone": "(514) 123-4567",
    "email": "info@demenagement-express.qc.ca"
  }
}
```

## 🌐 Intégration Frontend (Exemple HTML/JavaScript)

### Formulaire de Contact avec Fetch API

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Demande de Déménagement</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: Arial, sans-serif; max-width: 600px; margin: 50px auto; padding: 20px; }
        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input, textarea { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; }
        textarea { min-height: 120px; resize: vertical; }
        button { background: #0066cc; color: white; padding: 12px 30px; border: none; border-radius: 5px; cursor: pointer; font-size: 16px; }
        button:hover { background: #0052a3; }
        button:disabled { background: #ccc; cursor: not-allowed; }
        .response { margin-top: 20px; padding: 20px; border-radius: 5px; }
        .success { background: #d4edda; border: 1px solid #c3e6cb; color: #155724; }
        .error { background: #f8d7da; border: 1px solid #f5c6cb; color: #721c24; }
        .loading { text-align: center; margin-top: 20px; }
    </style>
</head>
<body>
    <h1>🚚 Demande de Déménagement</h1>
    <p>Remplissez le formulaire ci-dessous et notre agent IA vous répondra instantanément!</p>

    <form id="movingForm">
        <div class="form-group">
            <label for="name">Nom complet *</label>
            <input type="text" id="name" name="name" required placeholder="Jean Tremblay">
        </div>

        <div class="form-group">
            <label for="email">Email *</label>
            <input type="email" id="email" name="email" required placeholder="jean@example.com">
        </div>

        <div class="form-group">
            <label for="phone">Téléphone *</label>
            <input type="tel" id="phone" name="phone" required placeholder="+1 (514) 123-4567">
        </div>

        <div class="form-group">
            <label for="message">Détails de votre demande *</label>
            <textarea id="message" name="message" required placeholder="Ex: Je voudrais une estimation pour un déménagement de Montréal à Laval le 15 juin. C'est un 4 1/2 au 2e étage avec ascenseur."></textarea>
        </div>

        <button type="submit" id="submitBtn">Envoyer ma demande</button>
    </form>

    <div id="loadingDiv" class="loading" style="display: none;">
        <p>⏳ Analyse de votre demande en cours...</p>
    </div>

    <div id="responseDiv" style="display: none;"></div>

    <script>
        const form = document.getElementById('movingForm');
        const submitBtn = document.getElementById('submitBtn');
        const loadingDiv = document.getElementById('loadingDiv');
        const responseDiv = document.getElementById('responseDiv');

        // Remplacer par votre vraie URL de webhook
        const WEBHOOK_URL = 'https://votre-instance-n8n.com/webhook/demenagement-webhook';

        form.addEventListener('submit', async (e) => {
            e.preventDefault();

            // Récupérer les données du formulaire
            const formData = {
                name: document.getElementById('name').value,
                email: document.getElementById('email').value,
                phone: document.getElementById('phone').value,
                message: document.getElementById('message').value
            };

            // Désactiver le bouton et afficher loading
            submitBtn.disabled = true;
            submitBtn.textContent = 'Envoi en cours...';
            loadingDiv.style.display = 'block';
            responseDiv.style.display = 'none';

            try {
                // Envoyer la requête
                const response = await fetch(WEBHOOK_URL, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(formData)
                });

                const data = await response.json();

                // Afficher la réponse
                if (data.success) {
                    responseDiv.className = 'response success';
                    responseDiv.innerHTML = `
                        <h3>✅ Demande reçue avec succès!</h3>
                        <p><strong>Référence:</strong> ${data.reference}</p>
                        <p>${data.message}</p>
                        ${data.estimation ? `
                            <p><strong>Estimation de prix:</strong> ${data.estimation.min}$ - ${data.estimation.max}$</p>
                        ` : ''}
                        <p><strong>Prochaines étapes:</strong> ${data.prochaines_etapes}</p>
                        <hr>
                        <p><strong>Contact:</strong></p>
                        <p>📞 ${data.contact.telephone}</p>
                        <p>✉️ ${data.contact.email}</p>
                    `;

                    // Réinitialiser le formulaire
                    form.reset();
                } else {
                    throw new Error('Erreur dans la réponse');
                }
            } catch (error) {
                responseDiv.className = 'response error';
                responseDiv.innerHTML = `
                    <h3>❌ Erreur</h3>
                    <p>Désolé, une erreur s'est produite. Veuillez réessayer ou nous contacter directement au (514) 123-4567.</p>
                `;
            } finally {
                // Réactiver le bouton et masquer loading
                submitBtn.disabled = false;
                submitBtn.textContent = 'Envoyer ma demande';
                loadingDiv.style.display = 'none';
                responseDiv.style.display = 'block';
            }
        });
    </script>
</body>
</html>
```

## 🔌 Intégration avec Chatbot

### Exemple avec un chatbot JavaScript

```javascript
// Configuration
const WEBHOOK_URL = 'https://votre-instance-n8n.com/webhook/demenagement-webhook';

// Fonction pour envoyer un message au bot
async function sendMessageToBot(userName, userEmail, userPhone, message) {
    try {
        const response = await fetch(WEBHOOK_URL, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                name: userName,
                email: userEmail,
                phone: userPhone,
                message: message
            })
        });

        const data = await response.json();
        return data;
    } catch (error) {
        console.error('Erreur:', error);
        return {
            success: false,
            message: "Désolé, je ne peux pas traiter votre demande pour le moment. Veuillez nous contacter au (514) 123-4567."
        };
    }
}

// Exemple d'utilisation
async function handleChatMessage() {
    const userName = 'Jean Tremblay';
    const userEmail = 'jean@example.com';
    const userPhone = '+15141234567';
    const userMessage = 'Je voudrais une estimation pour déménager le 15 juin';

    const botResponse = await sendMessageToBot(userName, userEmail, userPhone, userMessage);

    // Afficher la réponse dans le chat
    displayBotMessage(botResponse.message);

    if (botResponse.estimation) {
        displayBotMessage(`Estimation: ${botResponse.estimation.min}$ - ${botResponse.estimation.max}$`);
    }
}

function displayBotMessage(message) {
    // Votre code pour afficher le message dans l'interface du chat
    console.log('Bot:', message);
}
```

## 📱 Intégration WhatsApp Business

```javascript
// Exemple avec l'API WhatsApp Business (Twilio)
const twilio = require('twilio');

// Configuration Twilio
const accountSid = 'YOUR_ACCOUNT_SID';
const authToken = 'YOUR_AUTH_TOKEN';
const client = twilio(accountSid, authToken);

// Webhook pour recevoir les messages WhatsApp
app.post('/whatsapp-webhook', async (req, res) => {
    const from = req.body.From;
    const body = req.body.Body;
    const profileName = req.body.ProfileName;

    // Extraire le numéro de téléphone
    const phoneNumber = from.replace('whatsapp:', '');

    // Envoyer au bot IA
    const botResponse = await fetch(WEBHOOK_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            name: profileName,
            email: '', // À demander si nécessaire
            phone: phoneNumber,
            message: body
        })
    });

    const data = await botResponse.json();

    // Répondre sur WhatsApp
    await client.messages.create({
        from: 'whatsapp:+15141234567',
        to: from,
        body: data.message
    });

    res.sendStatus(200);
});
```

## 🧪 Tests Postman

### Collection Postman à Importer

```json
{
  "info": {
    "name": "Agent Secrétaire Déménagement",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "1. Demande d'Estimation",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"name\": \"Jean Tremblay\",\n  \"email\": \"jean@example.com\",\n  \"phone\": \"+15141234567\",\n  \"message\": \"Je voudrais une estimation pour un déménagement de Montréal à Québec le 15 décembre. C'est un 4 1/2 au 3e étage sans ascenseur.\"\n}"
        },
        "url": {
          "raw": "{{webhook_url}}",
          "host": ["{{webhook_url}}"]
        }
      }
    },
    {
      "name": "2. Réservation",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"name\": \"Marie Gagnon\",\n  \"email\": \"marie@example.com\",\n  \"phone\": \"+15149876543\",\n  \"message\": \"Je veux réserver un déménagement pour le 25 mai 2025 à 9h du matin à Laval.\"\n}"
        },
        "url": {
          "raw": "{{webhook_url}}",
          "host": ["{{webhook_url}}"]
        }
      }
    },
    {
      "name": "3. Question Générale",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"name\": \"Pierre Dubois\",\n  \"email\": \"pierre@example.com\",\n  \"phone\": \"+15147778888\",\n  \"message\": \"Est-ce que vous déménagez des pianos?\"\n}"
        },
        "url": {
          "raw": "{{webhook_url}}",
          "host": ["{{webhook_url}}"]
        }
      }
    }
  ],
  "variable": [
    {
      "key": "webhook_url",
      "value": "https://votre-instance-n8n.com/webhook/demenagement-webhook"
    }
  ]
}
```

## 📊 Monitoring et Analytics

### Requêtes SQL pour Suivre la Performance

```sql
-- Voir les demandes du jour
SELECT
    intention,
    COUNT(*) as nombre,
    AVG(estimation_min) as estimation_moyenne
FROM demandes_estimation
WHERE DATE(date_creation) = CURRENT_DATE
GROUP BY intention;

-- Taux de réponse de l'agent IA (dernières 24h)
SELECT
    COUNT(*) as total_interactions,
    COUNT(CASE WHEN resolu THEN 1 END) as resolutions,
    ROUND(100.0 * COUNT(CASE WHEN resolu THEN 1 END) / COUNT(*), 2) as taux_resolution_pourcent,
    AVG(duree_secondes) as duree_moyenne_secondes
FROM interactions_client
WHERE date_interaction > NOW() - INTERVAL '24 hours';

-- Top 5 des demandes par ville
SELECT
    ville_origine,
    COUNT(*) as nombre_demandes
FROM demandes_estimation
WHERE date_creation > NOW() - INTERVAL '7 days'
GROUP BY ville_origine
ORDER BY nombre_demandes DESC
LIMIT 5;
```

## 🎯 Scénarios de Test Complets

### Scénario 1: Parcours Client Complet (Estimation → Réservation)

1. **Demande initiale d'estimation**
```bash
curl -X POST https://votre-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{"name": "Test User", "email": "test@example.com", "phone": "+15141111111", "message": "Estimation pour déménagement 4 1/2 Montréal-Laval le 1er juin"}'
```

2. **Réservation suite à l'estimation**
```bash
curl -X POST https://votre-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -d '{"name": "Test User", "email": "test@example.com", "phone": "+15141111111", "message": "Je veux réserver pour le 1er juin à 9h comme discuté"}'
```

### Scénario 2: Test de Tous les Types d'Intentions

```bash
# Script de test complet
#!/bin/bash

WEBHOOK_URL="https://votre-n8n.com/webhook/demenagement-webhook"

echo "Test 1: Estimation..."
curl -X POST $WEBHOOK_URL -H "Content-Type: application/json" \
  -d '{"name":"Test1","email":"test1@ex.com","phone":"+15141111111","message":"Prix pour déménagement?"}' \
  && echo "\n✓ Test 1 OK\n"

echo "Test 2: Réservation..."
curl -X POST $WEBHOOK_URL -H "Content-Type: application/json" \
  -d '{"name":"Test2","email":"test2@ex.com","phone":"+15142222222","message":"Je veux réserver pour demain"}' \
  && echo "\n✓ Test 2 OK\n"

echo "Test 3: Question..."
curl -X POST $WEBHOOK_URL -H "Content-Type: application/json" \
  -d '{"name":"Test3","email":"test3@ex.com","phone":"+15143333333","message":"Quelles sont vos heures d'\''ouverture?"}' \
  && echo "\n✓ Test 3 OK\n"

echo "Test 4: Urgence..."
curl -X POST $WEBHOOK_URL -H "Content-Type: application/json" \
  -d '{"name":"Test4","email":"test4@ex.com","phone":"+15144444444","message":"URGENT! Je dois déménager demain!"}' \
  && echo "\n✓ Test 4 OK\n"

echo "Tous les tests sont terminés!"
```

## 🔐 Sécurité

### Ajouter une Clé API (Optionnel)

Si vous souhaitez sécuriser votre webhook avec une clé API:

1. Ajouter un nœud "Function" après le webhook
2. Vérifier la présence d'un header `X-API-Key`

```javascript
const apiKey = $input.item.json.headers['x-api-key'];
const validApiKey = 'votre-cle-secrete-ici';

if (apiKey !== validApiKey) {
  throw new Error('API Key invalide');
}

return $input.all();
```

3. Utiliser la clé dans vos requêtes:
```bash
curl -X POST https://votre-n8n.com/webhook/demenagement-webhook \
  -H "Content-Type: application/json" \
  -H "X-API-Key: votre-cle-secrete-ici" \
  -d '{"name":"Test","email":"test@ex.com","phone":"+15141234567","message":"Test"}'
```

---

**Note**: N'oubliez pas de remplacer `https://votre-instance-n8n.com` par votre vraie URL N8N!
