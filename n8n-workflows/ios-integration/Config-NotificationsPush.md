# Configuration des Notifications Push iOS

## 📱 Guide Complet d'Implémentation des Push Notifications

Ce guide explique comment configurer et utiliser les notifications push pour l'application Déménagement Express Québec.

---

## 🎯 Vue d'Ensemble

Les notifications push permettent d'envoyer des alertes aux utilisateurs iOS pour:
- ✅ Confirmation de demande reçue
- 📅 Rappel de déménagement (24h avant)
- 🚚 Déménageurs en route
- ✉️ Nouvelle estimation disponible
- 🔔 Changement de statut de réservation
- 💬 Réponse à une question

---

## 🔧 Configuration Apple Developer

### 1. Créer un App ID avec Push Notifications

1. Se connecter à [Apple Developer Portal](https://developer.apple.com/account/)
2. Aller dans **Certificates, Identifiers & Profiles**
3. Sélectionner **Identifiers** → **+** (nouveau)
4. Choisir **App IDs** → **Continue**
5. Sélectionner **App** → **Continue**
6. Remplir les informations:
   - **Description**: Déménagement Express Québec
   - **Bundle ID**: com.demenagementexpress.app (ou votre bundle ID)
   - **Explicit**: Cocher
7. Dans **Capabilities**, cocher:
   - ☑️ Push Notifications
   - ☑️ Background Modes (cocher Remote notifications)
8. **Continue** → **Register**

### 2. Générer un Certificat Push Notification

#### Option A: Certificat APNs (Authentication Key) - Recommandé

1. Dans **Certificates, Identifiers & Profiles**
2. **Keys** → **+** (nouveau)
3. Nom: "Déménagement Express Push Key"
4. Cocher **Apple Push Notifications service (APNs)**
5. **Continue** → **Register**
6. **Download** le fichier `.p8`
7. **Noter le Key ID** (ex: ABC123DEFG)
8. **Noter le Team ID** (visible en haut à droite)

⚠️ **IMPORTANT**: Sauvegarder le fichier `.p8` en sécurité - il ne peut être téléchargé qu'une seule fois!

#### Option B: Certificat SSL (Legacy)

1. Sur votre Mac, ouvrir **Keychain Access**
2. Menu **Keychain Access** → **Certificate Assistant** → **Request a Certificate from a Certificate Authority**
3. Email: votre email
4. Common Name: Déménagement Express Push Cert
5. **Saved to disk** → **Continue**
6. Sauvegarder le fichier `.certSigningRequest`

7. Retourner sur Apple Developer Portal
8. **Certificates** → **+** (nouveau)
9. Sélectionner **Apple Push Notification service SSL (Sandbox & Production)**
10. Sélectionner votre App ID
11. **Upload** le fichier `.certSigningRequest`
12. **Download** le certificat généré `.cer`

13. Double-cliquer sur le `.cer` pour l'installer dans Keychain
14. Dans Keychain, trouver le certificat
15. Clic droit → **Export**
16. Format: **Personal Information Exchange (.p12)**
17. Sauvegarder avec un mot de passe sécurisé

### 3. Créer un Provisioning Profile

1. **Profiles** → **+** (nouveau)
2. Choisir **iOS App Development** (ou **App Store** pour production)
3. Sélectionner votre App ID
4. Sélectionner votre certificat de développement
5. Sélectionner vos devices de test
6. Nom: "Déménagement Express Dev Profile"
7. **Generate** → **Download**
8. Double-cliquer pour installer dans Xcode

---

## 🔐 Configuration Backend (N8N)

### 1. Ajouter un Node APNs dans N8N

N8N ne supporte pas nativement APNs, donc vous avez deux options:

#### Option A: Utiliser un Service Tiers (Recommandé)

**Firebase Cloud Messaging (FCM)**

1. Créer un projet Firebase: https://console.firebase.google.com/
2. Ajouter une application iOS
3. Télécharger `GoogleService-Info.plist`
4. Uploader votre APNs Auth Key (.p8) dans Firebase

5. Dans N8N, utiliser le node **HTTP Request** pour envoyer via FCM:

```json
{
  "method": "POST",
  "url": "https://fcm.googleapis.com/fcm/send",
  "headers": {
    "Authorization": "key=YOUR_FCM_SERVER_KEY",
    "Content-Type": "application/json"
  },
  "body": {
    "to": "DEVICE_TOKEN",
    "notification": {
      "title": "Demande reçue!",
      "body": "Votre demande #12345 a été reçue et est en cours de traitement.",
      "sound": "default"
    },
    "data": {
      "reference": "EST-2025-001234",
      "type": "estimation"
    }
  }
}
```

**OneSignal**

1. Créer un compte sur [OneSignal](https://onesignal.com/)
2. Créer une nouvelle app iOS
3. Uploader votre certificat .p12 ou Auth Key .p8
4. Récupérer votre App ID et REST API Key

5. Dans N8N, utiliser le node **OneSignal**:
   - **Operation**: Send Notification
   - **App ID**: Votre OneSignal App ID
   - **API Key**: Votre REST API Key
   - **Include Player IDs**: Liste des device tokens

#### Option B: Implémentation Custom avec Node.js

Créer un serveur Node.js intermédiaire:

```javascript
// server.js
const apn = require('apn');
const express = require('express');
const app = express();

app.use(express.json());

// Configuration APNs
const options = {
  token: {
    key: "path/to/AuthKey_ABC123DEFG.p8",
    keyId: "ABC123DEFG",
    teamId: "TEAM123456"
  },
  production: false // true pour production
};

const apnProvider = new apn.Provider(options);

// Endpoint pour envoyer une notification
app.post('/send-push', async (req, res) => {
  const { deviceToken, title, body, data } = req.body;

  const notification = new apn.Notification();
  notification.alert = {
    title: title,
    body: body
  };
  notification.sound = "default";
  notification.badge = 1;
  notification.payload = data || {};
  notification.topic = "com.demenagementexpress.app";

  try {
    const result = await apnProvider.send(notification, deviceToken);
    res.json({ success: true, result });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.listen(3000, () => {
  console.log('APNs server running on port 3000');
});
```

### 2. Workflow N8N avec Notifications

Ajouter ces nodes à votre workflow existant:

```json
{
  "name": "Envoyer Notification Push",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "method": "POST",
    "url": "https://your-push-server.com/send-push",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "bodyParameters": {
      "parameters": [
        {
          "name": "deviceToken",
          "value": "={{ $('Get Client Info').item.json.device_token }}"
        },
        {
          "name": "title",
          "value": "Demande reçue!"
        },
        {
          "name": "body",
          "value": "={{ $('Parse Réponse IA').item.json.reponse_client }}"
        },
        {
          "name": "data",
          "value": {
            "reference": "={{ $('Parse Réponse IA').item.json.reference }}",
            "type": "estimation"
          }
        }
      ]
    }
  },
  "position": [1800, 400]
}
```

---

## 📱 Configuration iOS App

### 1. Activer Push Notifications dans Xcode

1. Ouvrir votre projet dans Xcode
2. Sélectionner votre **Target** → **Signing & Capabilities**
3. Cliquer **+ Capability**
4. Ajouter **Push Notifications**
5. Ajouter **Background Modes**
   - Cocher **Remote notifications**

### 2. Configuration dans Info.plist

Aucune configuration spéciale requise pour les push notifications de base.

### 3. Implémenter le Code

**AppDelegate.swift** (ou App.swift pour SwiftUI)

```swift
import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Configurer les notifications
        UNUserNotificationCenter.current().delegate = self

        // Demander l'autorisation
        requestNotificationPermission()

        return true
    }

    // Demander l'autorisation pour les notifications
    func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()

        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Erreur autorisation notifications: \(error)")
                return
            }

            if granted {
                print("✅ Autorisation notifications accordée")

                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            } else {
                print("❌ Autorisation notifications refusée")
            }
        }
    }

    // Succès de l'enregistrement
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("📱 Device Token: \(token)")

        // Envoyer le token à votre backend
        envoyerTokenAuServeur(token)
    }

    // Échec de l'enregistrement
    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("❌ Erreur enregistrement notifications: \(error)")
    }

    // Envoyer le token au serveur
    func envoyerTokenAuServeur(_ token: String) {
        let url = URL(string: "https://your-backend.com/api/register-device")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "device_token": token,
            "platform": "ios",
            "app_version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Erreur envoi token: \(error)")
                return
            }

            print("✅ Token envoyé au serveur")
        }.resume()
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension AppDelegate: UNUserNotificationCenterDelegate {

    // Notification reçue quand l'app est au premier plan
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        print("📬 Notification reçue (app au premier plan)")

        // Afficher la notification même si l'app est ouverte
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }

    // L'utilisateur a tapé sur la notification
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        print("👆 Utilisateur a tapé sur la notification")

        let userInfo = response.notification.request.content.userInfo

        // Extraire les données custom
        if let reference = userInfo["reference"] as? String,
           let type = userInfo["type"] as? String {

            print("Type: \(type), Référence: \(reference)")

            // Navigation vers l'écran approprié
            navigateToScreen(type: type, reference: reference)
        }

        completionHandler()
    }

    // Navigation basée sur le type de notification
    func navigateToScreen(type: String, reference: String) {
        // TODO: Implémenter la navigation
        // Ex: Ouvrir l'écran de détails de la demande

        DispatchQueue.main.async {
            // Navigation ici
        }
    }
}
```

### 4. SwiftUI Version

**DemenagementExpressApp.swift**

```swift
import SwiftUI
import UserNotifications

@main
struct DemenagementExpressApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var notificationManager = NotificationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notificationManager)
                .onAppear {
                    notificationManager.requestPermission()
                }
        }
    }
}

class NotificationManager: NSObject, ObservableObject {
    @Published var deviceToken: String = ""
    @Published var lastNotification: [String: Any]?

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }

    func registerDeviceToken(_ token: String) {
        self.deviceToken = token

        // Envoyer au backend
        Task {
            await envoyerTokenAuServeur(token)
        }
    }

    private func envoyerTokenAuServeur(_ token: String) async {
        // Implémenter l'envoi
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        DispatchQueue.main.async {
            self.lastNotification = userInfo
        }
        completionHandler()
    }
}
```

---

## 🧪 Tests

### 1. Test Local avec Simulator

⚠️ **ATTENTION**: Le simulateur iOS **ne supporte PAS** les vraies push notifications. Vous devez tester sur un appareil physique.

Cependant, vous pouvez tester les **local notifications**:

```swift
// Test de notification locale
func testLocalNotification() {
    let content = UNMutableNotificationContent()
    content.title = "Test Notification"
    content.body = "Ceci est un test"
    content.sound = .default

    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
    let request = UNNotificationRequest(identifier: "test", content: content, trigger: trigger)

    UNUserNotificationCenter.current().add(request) { error in
        if let error = error {
            print("Erreur: \(error)")
        } else {
            print("Notification locale programmée")
        }
    }
}
```

### 2. Test sur Device Physique (Development)

1. Connecter votre iPhone/iPad
2. Sélectionner votre device dans Xcode
3. Build & Run
4. Accepter l'autorisation des notifications
5. Copier le Device Token affiché dans les logs
6. Utiliser un outil de test pour envoyer une notification

### 3. Outils de Test

**Pusher** (macOS App)
- Télécharger: https://github.com/noodlewerk/NWPusher
- Charger votre certificat .p12
- Entrer le device token
- Composer et envoyer une notification

**Terminal (apns-cli)**
```bash
# Installer
npm install -g apns-cli

# Envoyer une notification
apns send \
  --key AuthKey_ABC123.p8 \
  --key-id ABC123 \
  --team-id TEAM123 \
  --bundle-id com.demenagementexpress.app \
  --device-token YOUR_DEVICE_TOKEN \
  --title "Test" \
  --body "Message de test" \
  --sandbox
```

**cURL avec APNs HTTP/2**
```bash
curl -v \
  --http2 \
  --header "apns-topic: com.demenagementexpress.app" \
  --header "apns-push-type: alert" \
  --header "authorization: bearer $JWT_TOKEN" \
  --data '{"aps":{"alert":{"title":"Test","body":"Message"},"sound":"default"}}' \
  https://api.sandbox.push.apple.com/3/device/YOUR_DEVICE_TOKEN
```

---

## 📊 Types de Notifications pour l'App

### 1. Confirmation de Demande
```json
{
  "aps": {
    "alert": {
      "title": "Demande reçue!",
      "subtitle": "Déménagement Express",
      "body": "Votre demande d'estimation #12345 a été reçue."
    },
    "sound": "default",
    "badge": 1
  },
  "reference": "EST-2025-001234",
  "type": "estimation_received"
}
```

### 2. Estimation Disponible
```json
{
  "aps": {
    "alert": {
      "title": "Estimation disponible!",
      "body": "Votre estimation est prête: 850$ - 1200$"
    },
    "sound": "default",
    "badge": 1
  },
  "reference": "EST-2025-001234",
  "type": "estimation_ready",
  "estimation_min": 850,
  "estimation_max": 1200
}
```

### 3. Rappel 24h
```json
{
  "aps": {
    "alert": {
      "title": "Rappel: Déménagement demain!",
      "body": "Votre déménagement est prévu demain à 9h00"
    },
    "sound": "default",
    "badge": 1,
    "category": "REMINDER_24H"
  },
  "reference": "RES-2025-005678",
  "type": "reminder_24h",
  "date": "2025-06-15",
  "time": "09:00"
}
```

### 4. Déménageurs En Route
```json
{
  "aps": {
    "alert": {
      "title": "Déménageurs en route!",
      "body": "Notre équipe arrive dans 30 minutes"
    },
    "sound": "notification_important.wav",
    "badge": 1
  },
  "reference": "RES-2025-005678",
  "type": "team_on_way",
  "eta_minutes": 30
}
```

---

## 🔔 Notification Actions (iOS)

Permettre aux utilisateurs de répondre directement depuis la notification:

```swift
func setupNotificationCategories() {
    // Action: Confirmer
    let confirmAction = UNNotificationAction(
        identifier: "CONFIRM_ACTION",
        title: "Confirmer",
        options: [.foreground]
    )

    // Action: Reporter
    let rescheduleAction = UNNotificationAction(
        identifier: "RESCHEDULE_ACTION",
        title: "Reporter",
        options: [.foreground]
    )

    // Action: Annuler
    let cancelAction = UNNotificationAction(
        identifier: "CANCEL_ACTION",
        title: "Annuler",
        options: [.destructive]
    )

    // Catégorie: Rappel 24h
    let reminderCategory = UNNotificationCategory(
        identifier: "REMINDER_24H",
        actions: [confirmAction, rescheduleAction, cancelAction],
        intentIdentifiers: [],
        options: []
    )

    // Enregistrer les catégories
    UNUserNotificationCenter.current().setNotificationCategories([reminderCategory])
}

// Gérer les actions
extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        switch response.actionIdentifier {
        case "CONFIRM_ACTION":
            // Confirmer le déménagement
            print("Utilisateur a confirmé")

        case "RESCHEDULE_ACTION":
            // Ouvrir l'écran de modification
            print("Utilisateur veut reporter")

        case "CANCEL_ACTION":
            // Annuler le déménagement
            print("Utilisateur a annulé")

        default:
            break
        }

        completionHandler()
    }
}
```

---

## 🐛 Troubleshooting

### Problème: "Failed to register for remote notifications"

**Solutions:**
1. Vérifier que vous testez sur un appareil physique (pas simulateur)
2. Vérifier que Push Notifications est activé dans Capabilities
3. Vérifier que le Provisioning Profile inclut Push Notifications
4. Vérifier la connexion internet
5. Désactiver/Réactiver Push Notifications dans Capabilities

### Problème: Token non reçu

**Solutions:**
1. Vérifier les logs Xcode
2. Vérifier que l'autorisation a été accordée
3. Redémarrer l'app
4. Supprimer et réinstaller l'app

### Problème: Notifications non reçues

**Solutions:**
1. Vérifier que le token est correct
2. Vérifier le certificat/key APNs
3. Vérifier l'environnement (sandbox vs production)
4. Vérifier le Bundle ID dans la notification
5. Vérifier les logs du serveur APNs

### Problème: "Bad device token"

**Solutions:**
1. Le token a peut-être changé - demander un nouveau token
2. Vérifier l'environnement (dev token sur prod ou vice-versa)
3. Vérifier que le token est pour le bon Bundle ID

---

## 📚 Ressources

- [Apple Push Notification Service](https://developer.apple.com/documentation/usernotifications)
- [Sending Push Notifications](https://developer.apple.com/documentation/usernotifications/sending-push-notifications-using-command-line-tools)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging/ios/client)
- [OneSignal Documentation](https://documentation.onesignal.com/docs/ios-sdk-setup)

---

**© 2025 Déménagement Express Québec**
