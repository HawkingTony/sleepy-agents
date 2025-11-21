//
//  DemenagementAPI.swift
//  SDK pour l'intégration de l'Agent Secrétaire IA Déménagement Express Québec
//
//  Compatible: iOS 15.0+
//  Language: Swift 5.9+
//

import Foundation

// MARK: - Configuration

/// Configuration principale de l'API
public struct DemenagementAPIConfig {
    /// URL de base du webhook N8N
    public var baseURL: String

    /// Clé API pour sécurité (optionnelle)
    public var apiKey: String?

    /// Timeout des requêtes en secondes
    public var requestTimeout: TimeInterval

    /// Activer les logs de débogage
    public var enableLogging: Bool

    public init(
        baseURL: String,
        apiKey: String? = nil,
        requestTimeout: TimeInterval = 30.0,
        enableLogging: Bool = false
    ) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.requestTimeout = requestTimeout
        self.enableLogging = enableLogging
    }
}

// MARK: - Models

/// Requête de demande de déménagement
public struct DemenagementRequest: Codable {
    public let name: String
    public let email: String
    public let phone: String
    public let message: String

    public init(name: String, email: String, phone: String, message: String) {
        self.name = name
        self.email = email
        self.phone = phone
        self.message = message
    }
}

/// Estimation de prix
public struct Estimation: Codable {
    public let min: Double
    public let max: Double

    enum CodingKeys: String, CodingKey {
        case min
        case max
    }
}

/// Informations de contact
public struct ContactInfo: Codable {
    public let telephone: String
    public let email: String

    enum CodingKeys: String, CodingKey {
        case telephone
        case email
    }
}

/// Réponse de l'API
public struct DemenagementResponse: Codable {
    public let success: Bool
    public let message: String
    public let intention: String
    public let estimation: Estimation?
    public let informations_manquantes: String?
    public let prochaines_etapes: String
    public let reference: String
    public let contact: ContactInfo

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case intention
        case estimation
        case informations_manquantes
        case prochaines_etapes
        case reference
        case contact
    }
}

// MARK: - Errors

/// Erreurs possibles de l'API
public enum DemenagementAPIError: LocalizedError {
    case invalidURL
    case invalidRequest
    case networkError(Error)
    case serverError(statusCode: Int, message: String?)
    case decodingError(Error)
    case noData
    case unauthorized
    case timeout
    case unknown

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .invalidRequest:
            return "Requête invalide"
        case .networkError(let error):
            return "Erreur réseau: \(error.localizedDescription)"
        case .serverError(let code, let message):
            if let msg = message {
                return "Erreur serveur (\(code)): \(msg)"
            }
            return "Erreur serveur: \(code)"
        case .decodingError(let error):
            return "Erreur de décodage: \(error.localizedDescription)"
        case .noData:
            return "Aucune donnée reçue"
        case .unauthorized:
            return "Non autorisé - Vérifiez votre clé API"
        case .timeout:
            return "Délai d'attente dépassé"
        case .unknown:
            return "Erreur inconnue"
        }
    }
}

// MARK: - API Client

/// Client API pour communiquer avec l'agent secrétaire IA
public class DemenagementAPI {

    /// Instance partagée (singleton)
    public static let shared = DemenagementAPI()

    /// Configuration de l'API
    public var config: DemenagementAPIConfig

    /// Session URL personnalisée
    private var urlSession: URLSession

    /// Initialiser avec configuration
    public init(config: DemenagementAPIConfig = DemenagementAPIConfig(
        baseURL: "https://your-n8n.com/webhook/demenagement-webhook"
    )) {
        self.config = config

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = config.requestTimeout
        configuration.timeoutIntervalForResource = config.requestTimeout * 2

        self.urlSession = URLSession(configuration: configuration)
    }

    // MARK: - Public Methods

    /// Envoyer une demande de déménagement
    /// - Parameter request: Les informations de la demande
    /// - Returns: La réponse de l'agent IA
    /// - Throws: DemenagementAPIError en cas d'erreur
    public func envoyerDemande(_ request: DemenagementRequest) async throws -> DemenagementResponse {
        guard let url = URL(string: config.baseURL) else {
            throw DemenagementAPIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Ajouter la clé API si configurée
        if let apiKey = config.apiKey {
            urlRequest.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        }

        // Encoder le body
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw DemenagementAPIError.invalidRequest
        }

        if config.enableLogging {
            logRequest(urlRequest)
        }

        // Effectuer la requête
        do {
            let (data, response) = try await urlSession.data(for: urlRequest)

            if config.enableLogging {
                logResponse(response, data: data)
            }

            // Vérifier le code de statut HTTP
            guard let httpResponse = response as? HTTPURLResponse else {
                throw DemenagementAPIError.unknown
            }

            switch httpResponse.statusCode {
            case 200...299:
                // Succès - décoder la réponse
                do {
                    let decoder = JSONDecoder()
                    let apiResponse = try decoder.decode(DemenagementResponse.self, from: data)
                    return apiResponse
                } catch {
                    throw DemenagementAPIError.decodingError(error)
                }

            case 401, 403:
                throw DemenagementAPIError.unauthorized

            case 408:
                throw DemenagementAPIError.timeout

            default:
                let errorMessage = String(data: data, encoding: .utf8)
                throw DemenagementAPIError.serverError(
                    statusCode: httpResponse.statusCode,
                    message: errorMessage
                )
            }

        } catch let error as DemenagementAPIError {
            throw error
        } catch {
            if let urlError = error as? URLError {
                if urlError.code == .timedOut {
                    throw DemenagementAPIError.timeout
                }
            }
            throw DemenagementAPIError.networkError(error)
        }
    }

    /// Valider les données d'une demande
    /// - Parameter request: La demande à valider
    /// - Returns: Tuple (isValid, erreurs)
    public func validerDemande(_ request: DemenagementRequest) -> (isValid: Bool, erreurs: [String]) {
        var erreurs: [String] = []

        // Valider le nom
        if request.name.trimmingCharacters(in: .whitespaces).isEmpty {
            erreurs.append("Le nom est requis")
        }

        // Valider l'email
        if !request.email.isValidEmail() {
            erreurs.append("L'adresse email est invalide")
        }

        // Valider le téléphone
        if !request.phone.isValidPhoneNumber() {
            erreurs.append("Le numéro de téléphone est invalide")
        }

        // Valider le message
        if request.message.trimmingCharacters(in: .whitespaces).isEmpty {
            erreurs.append("Le message est requis")
        }

        return (erreurs.isEmpty, erreurs)
    }

    // MARK: - Private Methods

    private func logRequest(_ request: URLRequest) {
        print("📤 [DemenagementAPI] Request:")
        print("   URL: \(request.url?.absoluteString ?? "unknown")")
        print("   Method: \(request.httpMethod ?? "unknown")")

        if let headers = request.allHTTPHeaderFields {
            print("   Headers: \(headers)")
        }

        if let body = request.httpBody,
           let bodyString = String(data: body, encoding: .utf8) {
            print("   Body: \(bodyString)")
        }
    }

    private func logResponse(_ response: URLResponse?, data: Data?) {
        print("📥 [DemenagementAPI] Response:")

        if let httpResponse = response as? HTTPURLResponse {
            print("   Status Code: \(httpResponse.statusCode)")
            print("   Headers: \(httpResponse.allHeaderFields)")
        }

        if let data = data,
           let responseString = String(data: data, encoding: .utf8) {
            print("   Data: \(responseString)")
        }
    }
}

// MARK: - Extensions

extension String {
    /// Valider si la chaîne est une adresse email valide
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self)
    }

    /// Valider si la chaîne est un numéro de téléphone valide
    func isValidPhoneNumber() -> Bool {
        // Format canadien/québécois: +1 (514) 123-4567 ou variations
        let phoneRegEx = "^[+]?[0-9\\s\\-\\(\\)]{10,}$"
        let phonePred = NSPredicate(format: "SELF MATCHES %@", phoneRegEx)
        return phonePred.evaluate(with: self)
    }
}

// MARK: - Convenience Methods

extension DemenagementAPI {

    /// Créer une demande d'estimation rapide
    public static func creerEstimation(
        nom: String,
        email: String,
        telephone: String,
        dateDeménagement: String,
        adresseOrigine: String,
        adresseDestination: String,
        détails: String = ""
    ) -> DemenagementRequest {
        let message = """
        Je voudrais une estimation pour un déménagement.

        Date souhaitée: \(dateDeménagement)
        De: \(adresseOrigine)
        Vers: \(adresseDestination)

        Détails: \(détails)
        """

        return DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: message
        )
    }

    /// Créer une demande de réservation rapide
    public static func creerReservation(
        nom: String,
        email: String,
        telephone: String,
        dateDeménagement: String,
        heurePreferee: String,
        adresseOrigine: String,
        adresseDestination: String,
        détails: String = ""
    ) -> DemenagementRequest {
        let message = """
        Je veux réserver un déménagement.

        Date: \(dateDeménagement)
        Heure préférée: \(heurePreferee)
        De: \(adresseOrigine)
        Vers: \(adresseDestination)

        Détails: \(détails)
        """

        return DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: message
        )
    }

    /// Créer une question générale
    public static func creerQuestion(
        nom: String,
        email: String,
        telephone: String,
        question: String
    ) -> DemenagementRequest {
        return DemenagementRequest(
            name: nom,
            email: email,
            phone: telephone,
            message: question
        )
    }
}

// MARK: - Cache (optionnel)

/// Cache local pour les demandes (offline support)
public class DemenagementCache {

    private let cacheKey = "com.demenagement.cache.demandes"

    /// Sauvegarder une demande en cache
    public func sauvegarder(_ request: DemenagementRequest) {
        var demandes = charger()
        demandes.append(request)

        if let encoded = try? JSONEncoder().encode(demandes) {
            UserDefaults.standard.set(encoded, forKey: cacheKey)
        }
    }

    /// Charger toutes les demandes en cache
    public func charger() -> [DemenagementRequest] {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let demandes = try? JSONDecoder().decode([DemenagementRequest].self, from: data) else {
            return []
        }
        return demandes
    }

    /// Supprimer une demande du cache
    public func supprimer(at index: Int) {
        var demandes = charger()
        guard index < demandes.count else { return }
        demandes.remove(at: index)

        if let encoded = try? JSONEncoder().encode(demandes) {
            UserDefaults.standard.set(encoded, forKey: cacheKey)
        }
    }

    /// Vider tout le cache
    public func viderCache() {
        UserDefaults.standard.removeObject(forKey: cacheKey)
    }
}

// MARK: - Network Monitor (optionnel)

import Network

/// Moniteur de connectivité réseau
@available(iOS 12.0, *)
public class NetworkMonitor: ObservableObject {

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    @Published public var isConnected: Bool = true
    @Published public var connectionType: NWInterface.InterfaceType?

    public init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.connectionType = path.availableInterfaces.first?.type
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

// MARK: - Usage Example

/*

 // Configuration
 let config = DemenagementAPIConfig(
     baseURL: "https://your-n8n.com/webhook/demenagement-webhook",
     apiKey: "your-secret-key",
     enableLogging: true
 )

 let api = DemenagementAPI(config: config)

 // Créer une demande
 let request = DemenagementRequest(
     name: "Jean Tremblay",
     email: "jean@example.com",
     phone: "+15141234567",
     message: "Je voudrais une estimation pour un déménagement de Montréal à Québec le 15 juin."
 )

 // Valider la demande
 let (isValid, erreurs) = api.validerDemande(request)
 if !isValid {
     print("Erreurs: \(erreurs)")
     return
 }

 // Envoyer la demande
 Task {
     do {
         let response = try await api.envoyerDemande(request)
         print("Succès: \(response.message)")

         if let estimation = response.estimation {
             print("Estimation: \(estimation.min)$ - \(estimation.max)$")
         }
     } catch {
         print("Erreur: \(error.localizedDescription)")
     }
 }

 // Ou utiliser les méthodes de convenance
 let estimationRequest = DemenagementAPI.creerEstimation(
     nom: "Marie Gagnon",
     email: "marie@example.com",
     telephone: "+15149876543",
     dateDeménagement: "25 mai 2025",
     adresseOrigine: "123 rue Principale, Laval",
     adresseDestination: "456 boulevard Central, Laval"
 )

 */
