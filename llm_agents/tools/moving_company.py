import json
from datetime import datetime, timedelta
from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from llm_agents.tools.base import ToolInterface


class MovingCompanyDatabase(BaseModel):
    """Base de données simulée pour la compagnie de déménagement."""

    appointments: Dict = Field(default_factory=dict)
    quotes: List[Dict] = Field(default_factory=list)
    customers: Dict = Field(default_factory=dict)

    def __init__(self, **data):
        super().__init__(**data)
        # Initialiser avec des données de base
        self.services = {
            "demenagement_local": {
                "nom": "Déménagement local",
                "description": "Déménagement dans la région métropolitaine",
                "tarif_base": 95.0,
                "unite": "heure",
                "personnel_minimum": 2
            },
            "demenagement_longue_distance": {
                "nom": "Déménagement longue distance",
                "description": "Déménagement entre villes ou provinces",
                "tarif_base": 150.0,
                "unite": "heure",
                "frais_km": 2.5
            },
            "livraison": {
                "nom": "Service de livraison",
                "description": "Livraison d'articles et colis",
                "tarif_base": 75.0,
                "unite": "livraison"
            },
            "emballage": {
                "nom": "Service d'emballage",
                "description": "Emballage professionnel de vos biens",
                "tarif_base": 45.0,
                "unite": "heure"
            },
            "entreposage": {
                "nom": "Entreposage",
                "description": "Entreposage sécurisé temporaire",
                "tarif_base": 200.0,
                "unite": "mois"
            }
        }

        self.available_slots = self._generate_available_slots()

    def _generate_available_slots(self) -> List[str]:
        """Génère des plages horaires disponibles pour les 30 prochains jours."""
        slots = []
        base_date = datetime.now()
        for day in range(1, 31):
            date = base_date + timedelta(days=day)
            if date.weekday() < 6:  # Lundi à Samedi
                for hour in [8, 10, 13, 15]:
                    slots.append(f"{date.strftime('%Y-%m-%d')} {hour}:00")
        return slots


class MovingCompanyTool(ToolInterface):
    """
    Outil de secrétariat pour compagnie de déménagement québécoise.
    Gère les rendez-vous, soumissions, informations clients et FAQ.
    """

    name: str = "Moving Company Secretary"
    description: str = (
        "Secrétaire virtuel pour compagnie de déménagement au Québec. "
        "Utilisez cet outil pour:\n"
        "- 'rendez-vous:date:heure:nom:telephone' pour prendre un rendez-vous\n"
        "- 'disponibilite:date' pour vérifier les disponibilités\n"
        "- 'soumission:type_service:details' pour créer une soumission\n"
        "- 'services' pour lister tous les services offerts\n"
        "- 'estimation:type_service:heures:distance_km' pour calculer un prix estimé\n"
        "- 'info:sujet' pour obtenir des informations (horaire, zone, paiement, assurance)\n"
        "- 'liste_rendez_vous' pour voir tous les rendez-vous planifiés\n"
        "Réponses en français, adapté au contexte québécois."
    )

    database: MovingCompanyDatabase = Field(default_factory=MovingCompanyDatabase)

    def use(self, input_text: str) -> str:
        """Traite les demandes du secrétariat."""
        input_text = input_text.strip()
        parts = input_text.split(":")
        command = parts[0].lower()

        try:
            if command == "rendez-vous" or command == "rendezvous":
                return self._book_appointment(parts)
            elif command == "disponibilite" or command == "disponibilité":
                return self._check_availability(parts)
            elif command == "soumission":
                return self._create_quote(parts)
            elif command == "services":
                return self._list_services()
            elif command == "estimation":
                return self._calculate_estimate(parts)
            elif command == "info":
                return self._get_info(parts)
            elif command == "liste_rendez_vous":
                return self._list_appointments()
            else:
                return self._help_message()
        except Exception as e:
            return f"Erreur lors du traitement de la demande: {str(e)}\n\n{self._help_message()}"

    def _book_appointment(self, parts: List[str]) -> str:
        """Prendre un rendez-vous."""
        if len(parts) < 5:
            return "Format: rendez-vous:AAAA-MM-JJ:HH:MM:Nom Client:Téléphone"

        date = parts[1]
        time = parts[2]
        name = parts[3]
        phone = parts[4]

        datetime_str = f"{date} {time}"

        # Vérifier si la plage est disponible
        if datetime_str not in self.database.available_slots:
            return (
                f"❌ Désolé, la plage horaire {datetime_str} n'est pas disponible.\n\n"
                "Plages disponibles cette semaine:\n" +
                "\n".join(self.database.available_slots[:10])
            )

        # Créer le rendez-vous
        appointment_id = f"RDV-{len(self.database.appointments) + 1:04d}"
        self.database.appointments[appointment_id] = {
            "id": appointment_id,
            "date_heure": datetime_str,
            "nom": name,
            "telephone": phone,
            "statut": "confirmé"
        }

        # Retirer le créneau des disponibilités
        self.database.available_slots.remove(datetime_str)

        return (
            f"✅ Rendez-vous confirmé!\n\n"
            f"📋 Numéro: {appointment_id}\n"
            f"📅 Date: {date}\n"
            f"🕐 Heure: {time}\n"
            f"👤 Client: {name}\n"
            f"📞 Téléphone: {phone}\n\n"
            f"Un courriel de confirmation sera envoyé. "
            f"Merci de nous avoir choisis!"
        )

    def _check_availability(self, parts: List[str]) -> str:
        """Vérifier les disponibilités."""
        if len(parts) < 2:
            # Retourner les 15 prochaines disponibilités
            available = self.database.available_slots[:15]
            return (
                "📅 Prochaines disponibilités:\n\n" +
                "\n".join([f"- {slot}" for slot in available])
            )

        date = parts[1]
        available_on_date = [
            slot for slot in self.database.available_slots
            if slot.startswith(date)
        ]

        if not available_on_date:
            return f"❌ Aucune disponibilité pour la date {date}"

        return (
            f"📅 Disponibilités pour le {date}:\n\n" +
            "\n".join([f"- {slot}" for slot in available_on_date])
        )

    def _create_quote(self, parts: List[str]) -> str:
        """Créer une soumission."""
        if len(parts) < 3:
            return "Format: soumission:type_service:détails (ex: soumission:demenagement_local:3 chambres, Montréal à Laval)"

        service_type = parts[1]
        details = ":".join(parts[2:])

        if service_type not in self.database.services:
            return f"❌ Service '{service_type}' non reconnu. Utilisez 'services' pour voir la liste."

        quote_id = f"SOUM-{len(self.database.quotes) + 1:04d}"
        service = self.database.services[service_type]

        quote = {
            "id": quote_id,
            "date": datetime.now().strftime("%Y-%m-%d"),
            "service": service["nom"],
            "details": details,
            "tarif_base": service["tarif_base"],
            "statut": "en_attente"
        }

        self.database.quotes.append(quote)

        return (
            f"📝 Soumission créée!\n\n"
            f"Numéro: {quote_id}\n"
            f"Service: {service['nom']}\n"
            f"Détails: {details}\n"
            f"Tarif de base: {service['tarif_base']}$ / {service['unite']}\n\n"
            f"Un estimateur vous contactera dans les 24h pour finaliser la soumission."
        )

    def _list_services(self) -> str:
        """Lister tous les services offerts."""
        services_text = "🚚 Services offerts par notre compagnie:\n\n"

        for key, service in self.database.services.items():
            services_text += (
                f"📦 {service['nom']}\n"
                f"   {service['description']}\n"
                f"   Tarif: {service['tarif_base']}$ / {service['unite']}\n\n"
            )

        services_text += (
            "\n💡 Pour obtenir une soumission, utilisez:\n"
            "   soumission:type_service:vos détails"
        )

        return services_text

    def _calculate_estimate(self, parts: List[str]) -> str:
        """Calculer une estimation de prix."""
        if len(parts) < 3:
            return "Format: estimation:type_service:nombre_heures[:distance_km]"

        service_type = parts[1]

        if service_type not in self.database.services:
            return f"❌ Service '{service_type}' non reconnu."

        service = self.database.services[service_type]

        try:
            hours = float(parts[2])
            distance_km = float(parts[3]) if len(parts) > 3 else 0

            base_cost = service["tarif_base"] * hours

            # Ajouter frais de distance si applicable
            distance_cost = 0
            if "frais_km" in service and distance_km > 0:
                distance_cost = service["frais_km"] * distance_km

            # Taxes québécoises (TPS 5% + TVQ 9.975%)
            subtotal = base_cost + distance_cost
            tps = subtotal * 0.05
            tvq = subtotal * 0.09975
            total = subtotal + tps + tvq

            return (
                f"💰 Estimation pour {service['nom']}:\n\n"
                f"Tarif de base: {base_cost:.2f}$\n" +
                (f"Frais de distance ({distance_km} km): {distance_cost:.2f}$\n" if distance_cost > 0 else "") +
                f"Sous-total: {subtotal:.2f}$\n"
                f"TPS (5%): {tps:.2f}$\n"
                f"TVQ (9.975%): {tvq:.2f}$\n"
                f"─────────────────\n"
                f"TOTAL: {total:.2f}$\n\n"
                f"⚠️ Estimation approximative. Soumission finale après évaluation."
            )
        except ValueError:
            return "❌ Erreur: les heures et distance doivent être des nombres."

    def _get_info(self, parts: List[str]) -> str:
        """Obtenir des informations sur la compagnie."""
        if len(parts) < 2:
            return self._help_message()

        topic = parts[1].lower()

        info_database = {
            "horaire": (
                "🕐 Heures d'ouverture:\n\n"
                "Lundi - Vendredi: 7h00 - 18h00\n"
                "Samedi: 8h00 - 16h00\n"
                "Dimanche: Fermé\n\n"
                "📞 Urgences 24/7: 1-888-DEMENAGE"
            ),
            "zone": (
                "🗺️ Zones de service:\n\n"
                "- Grand Montréal et environs\n"
                "- Laval, Rive-Sud, Rive-Nord\n"
                "- Tout le Québec pour longue distance\n"
                "- Service interprovincial disponible\n\n"
                "Contactez-nous pour confirmation de votre zone."
            ),
            "paiement": (
                "💳 Modes de paiement acceptés:\n\n"
                "- Comptant\n"
                "- Cartes de crédit (Visa, Mastercard, Amex)\n"
                "- Débit Interac\n"
                "- Virement bancaire\n"
                "- Chèque certifié\n\n"
                "💰 Dépôt de 25% requis à la réservation"
            ),
            "assurance": (
                "🛡️ Assurance et protection:\n\n"
                "- Assurance responsabilité civile complète\n"
                "- Protection de base incluse (0.60$/lb)\n"
                "- Assurance valeur totale disponible\n"
                "- Couverture des biens en entreposage\n\n"
                "Tous nos déménageurs sont formés et assurés."
            ),
            "contact": (
                "📞 Coordonnées:\n\n"
                "Téléphone: 514-555-MOVE (6683)\n"
                "Sans frais: 1-888-DEMENAGE\n"
                "Courriel: info@demenagement-qc.ca\n"
                "Site web: www.demenagement-qc.ca\n\n"
                "📍 Adresse:\n"
                "1234 Rue Principale\n"
                "Montréal, QC H1A 1A1"
            )
        }

        if topic in info_database:
            return info_database[topic]
        else:
            return (
                f"❌ Information '{topic}' non trouvée.\n\n"
                "Sujets disponibles: horaire, zone, paiement, assurance, contact"
            )

    def _list_appointments(self) -> str:
        """Lister tous les rendez-vous."""
        if not self.database.appointments:
            return "📅 Aucun rendez-vous planifié pour le moment."

        appointments_text = "📅 Rendez-vous planifiés:\n\n"

        for apt_id, apt in self.database.appointments.items():
            appointments_text += (
                f"• {apt['id']}\n"
                f"  Date/Heure: {apt['date_heure']}\n"
                f"  Client: {apt['nom']}\n"
                f"  Téléphone: {apt['telephone']}\n"
                f"  Statut: {apt['statut']}\n\n"
            )

        return appointments_text

    def _help_message(self) -> str:
        """Message d'aide."""
        return (
            "🤖 Secrétaire virtuel - Compagnie de déménagement Québec\n\n"
            "Commandes disponibles:\n\n"
            "📅 Rendez-vous:\n"
            "   rendez-vous:AAAA-MM-JJ:HH:MM:Nom:Téléphone\n"
            "   disponibilite[:date optionnelle]\n"
            "   liste_rendez_vous\n\n"
            "💰 Soumissions:\n"
            "   soumission:type_service:détails\n"
            "   estimation:type_service:heures[:distance_km]\n\n"
            "ℹ️ Informations:\n"
            "   services (liste tous les services)\n"
            "   info:sujet (horaire, zone, paiement, assurance, contact)\n\n"
            "Exemple: rendez-vous:2025-11-25:10:00:Jean Tremblay:514-555-1234"
        )


if __name__ == '__main__':
    # Tests
    tool = MovingCompanyTool()

    # Test: Lister les services
    print(tool.use("services"))
    print("\n" + "="*50 + "\n")

    # Test: Vérifier disponibilités
    print(tool.use("disponibilite"))
    print("\n" + "="*50 + "\n")

    # Test: Faire une estimation
    print(tool.use("estimation:demenagement_local:5:0"))
    print("\n" + "="*50 + "\n")

    # Test: Obtenir des infos
    print(tool.use("info:horaire"))
