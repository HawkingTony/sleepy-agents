# 🚚 Agent Secrétaire IA - Compagnie de Déménagement Québec

## Description

Agent IA intelligent spécialisé pour automatiser les tâches administratives d'une compagnie de déménagement et livraison basée au Québec. Cet agent agit comme un secrétaire virtuel bilingue (français prioritaire) capable de gérer les opérations quotidiennes et d'améliorer l'expérience client.

## 🎯 Fonctionnalités Principales

### 📅 Gestion des Rendez-vous
- Prise de rendez-vous automatisée
- Vérification des disponibilités en temps réel
- Confirmation instantanée avec numéro de référence
- Gestion des plages horaires (Lundi-Samedi, 8h-17h)

### 💰 Soumissions et Estimations
- Création rapide de soumissions
- Calcul automatique d'estimations de prix
- Inclusion des taxes québécoises (TPS 5% + TVQ 9.975%)
- Support pour frais de distance ($/km)

### 📦 Services Offerts
1. **Déménagement Local** - Région métropolitaine (95$/heure)
2. **Déménagement Longue Distance** - Inter-villes (150$/heure + 2.50$/km)
3. **Service de Livraison** - Colis et articles (75$/livraison)
4. **Emballage Professionnel** - Protection de vos biens (45$/heure)
5. **Entreposage** - Stockage temporaire sécurisé (200$/mois)

### ℹ️ Informations Automatisées
- Heures d'ouverture
- Zones de service
- Modes de paiement acceptés
- Assurances et protections
- Coordonnées de contact

## 🚀 Installation

### Prérequis
```bash
Python 3.7+
pip
```

### Installation des Dépendances
```bash
# Cloner le dépôt
git clone https://github.com/HawkingTony/sleepy-agents.git
cd sleepy-agents

# Installer les dépendances
pip install -r requirements.txt
pip install -e .
```

### Configuration
Configurer votre clé API OpenAI:
```bash
export OPENAI_API_KEY='votre-clé-api-ici'
```

## 📖 Utilisation

### Lancement de l'Agent Secrétaire
```bash
python run_moving_secretary.py
```

### Exemples d'Interactions

#### 1. Demander les Services Disponibles
```
Vous: Quels sont vos services disponibles?

Agent: [Affiche la liste complète des services avec tarifs]
```

#### 2. Prendre un Rendez-vous
```
Vous: Je voudrais prendre rendez-vous pour évaluer mon déménagement

Agent: [Vérifie les disponibilités et aide à planifier le rendez-vous]
```

#### 3. Obtenir une Estimation
```
Vous: Combien coûterait un déménagement de 5 heures de Montréal à Laval?

Agent: [Calcule l'estimation avec taxes incluses]
```

#### 4. Demander des Informations
```
Vous: Quelles sont vos heures d'ouverture?

Agent: [Fournit l'horaire complet et les coordonnées]
```

## 🛠️ Utilisation Technique

### Utilisation Directe de l'Outil

```python
from llm_agents import MovingCompanyTool

# Créer l'outil
tool = MovingCompanyTool()

# Lister les services
result = tool.use("services")
print(result)

# Vérifier disponibilités
result = tool.use("disponibilite:2025-11-25")
print(result)

# Calculer une estimation
result = tool.use("estimation:demenagement_local:5:0")
print(result)

# Prendre un rendez-vous
result = tool.use("rendez-vous:2025-11-25:10:00:Jean Tremblay:514-555-1234")
print(result)

# Obtenir des informations
result = tool.use("info:horaire")
print(result)
```

### Création d'un Agent Personnalisé

```python
from llm_agents import Agent, ChatLLM, MovingCompanyTool, PythonREPLTool

# Créer un agent avec outils personnalisés
agent = Agent(
    llm=ChatLLM(),
    tools=[
        MovingCompanyTool(),
        PythonREPLTool()
    ],
    max_loops=10
)

# Poser une question
result = agent.run("J'ai besoin d'une soumission pour un déménagement de 3 chambres")
print(result)
```

## 📋 Commandes de l'Outil MovingCompanyTool

### Gestion des Rendez-vous
```python
# Prendre un rendez-vous
"rendez-vous:AAAA-MM-JJ:HH:MM:Nom:Téléphone"
# Exemple: "rendez-vous:2025-11-25:10:00:Jean Tremblay:514-555-1234"

# Vérifier disponibilités (tous les créneaux)
"disponibilite"

# Vérifier disponibilités pour une date spécifique
"disponibilite:AAAA-MM-JJ"
# Exemple: "disponibilite:2025-11-25"

# Lister tous les rendez-vous
"liste_rendez_vous"
```

### Soumissions et Estimations
```python
# Créer une soumission
"soumission:type_service:détails"
# Exemple: "soumission:demenagement_local:3 chambres, Montréal à Laval"

# Calculer une estimation
"estimation:type_service:nombre_heures:distance_km"
# Exemple: "estimation:demenagement_local:5:0"
# Exemple: "estimation:demenagement_longue_distance:8:250"
```

### Informations
```python
# Lister tous les services
"services"

# Obtenir des informations spécifiques
"info:sujet"
# Sujets disponibles: horaire, zone, paiement, assurance, contact
# Exemples:
# "info:horaire"
# "info:paiement"
# "info:assurance"
```

## 🔧 Types de Services Supportés

| Code du Service | Description | Tarif de Base |
|----------------|-------------|---------------|
| `demenagement_local` | Déménagement région métropolitaine | 95$/heure |
| `demenagement_longue_distance` | Déménagement inter-villes | 150$/heure + 2.50$/km |
| `livraison` | Service de livraison | 75$/livraison |
| `emballage` | Emballage professionnel | 45$/heure |
| `entreposage` | Entreposage sécurisé | 200$/mois |

## 🌟 Avantages

### Pour les Clients
- ✅ Réponses instantanées 24/7
- ✅ Prise de rendez-vous simplifiée
- ✅ Estimations transparentes avec taxes
- ✅ Service en français
- ✅ Pas d'attente téléphonique

### Pour l'Entreprise
- ✅ Réduction des coûts administratifs
- ✅ Amélioration de la satisfaction client
- ✅ Disponibilité continue
- ✅ Gestion automatisée des données
- ✅ Traçabilité complète

## 🔐 Sécurité et Données

- Base de données en mémoire (pour démo)
- Pas de stockage permanent des données sensibles
- Recommandé d'intégrer avec une vraie BD pour production
- Conformité PIPEDA pour données personnelles

## 🚀 Prochaines Étapes / Améliorations Possibles

### Fonctionnalités Futures
- [ ] Intégration avec calendrier Google/Outlook
- [ ] Envoi automatique de confirmations par courriel/SMS
- [ ] Intégration de paiement en ligne
- [ ] Calcul de distance automatique via API Google Maps
- [ ] Support multilingue (français/anglais)
- [ ] Système de rappels automatiques
- [ ] Gestion des annulations et modifications
- [ ] Tableau de bord administrateur
- [ ] Exportation de rapports
- [ ] Intégration CRM

### Améliorations Techniques
- [ ] Base de données persistante (PostgreSQL, MongoDB)
- [ ] API REST pour intégration web/mobile
- [ ] Authentification et autorisation
- [ ] Logs et monitoring
- [ ] Tests unitaires et d'intégration
- [ ] Documentation API complète
- [ ] Conteneurisation (Docker)
- [ ] Déploiement cloud (AWS, Azure, GCP)

## 📞 Support et Contact

Pour toute question ou problème:
- **Issues GitHub**: [https://github.com/HawkingTony/sleepy-agents/issues](https://github.com/HawkingTony/sleepy-agents/issues)
- **Documentation**: Voir README.md principal

## 📄 Licence

Ce projet utilise la licence du projet parent sleepy-agents.

## 🙏 Remerciements

Basé sur le framework [sleepy-agents](https://github.com/mpaepper/llm_agents) par mpaepper.

---

**Note**: Cet agent est un exemple de démonstration. Pour une utilisation en production, des améliorations de sécurité, de persistance des données et d'intégration avec des systèmes réels sont nécessaires.