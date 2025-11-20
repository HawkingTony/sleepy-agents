#!/usr/bin/env python3
"""
Agent Secrétaire IA pour Compagnie de Déménagement - Québec

Cet agent agit comme un secrétaire virtuel intelligent pour automatiser
les tâches administratives d'une compagnie de déménagement québécoise.

Fonctionnalités:
- Gestion des rendez-vous et disponibilités
- Création de soumissions et estimations
- Informations sur les services offerts
- Réponses aux questions fréquentes
- Calcul automatique des prix avec taxes québécoises
- Interaction en français

Usage:
    python run_moving_secretary.py

Exemples de questions à poser:
    - "Quels sont vos services disponibles?"
    - "Je voudrais prendre rendez-vous pour un déménagement"
    - "Combien coûte un déménagement de 4 heures à Montréal?"
    - "Quelles sont vos heures d'ouverture?"
    - "J'ai besoin d'une soumission pour un déménagement de Montréal à Québec"
"""

from llm_agents import Agent, ChatLLM, MovingCompanyTool, PythonREPLTool


def print_welcome():
    """Affiche le message de bienvenue."""
    welcome_msg = """
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║     🚚  SECRÉTAIRE VIRTUEL IA - DÉMÉNAGEMENT QUÉBEC  🏠      ║
║                                                               ║
║  Bonjour! Je suis votre assistant virtuel pour tous vos      ║
║  besoins en déménagement et livraison au Québec.             ║
║                                                               ║
║  Je peux vous aider avec:                                    ║
║  • 📅 Prise de rendez-vous                                   ║
║  • 💰 Soumissions et estimations                             ║
║  • 📦 Informations sur nos services                          ║
║  • ℹ️  Questions générales                                   ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝

Posez votre question ou décrivez votre besoin:
(Tapez 'quit' ou 'exit' pour quitter)
"""
    print(welcome_msg)


def main():
    """Point d'entrée principal de l'application."""
    print_welcome()

    # Créer l'agent avec les outils appropriés
    agent = Agent(
        llm=ChatLLM(),
        tools=[
            MovingCompanyTool(),  # Outil principal de secrétariat
            PythonREPLTool()      # Pour calculs additionnels si nécessaire
        ],
        max_loops=10  # Limiter pour éviter trop d'itérations
    )

    # Mode interactif
    while True:
        print("\n" + "─" * 60)
        user_input = input("\n👤 Vous: ").strip()

        if not user_input:
            continue

        if user_input.lower() in ['quit', 'exit', 'quitter', 'sortir']:
            print("\n✨ Merci d'avoir utilisé notre service! Au revoir! 🚚\n")
            break

        try:
            print("\n🤖 Assistant: En traitement...\n")
            result = agent.run(user_input)
            print(f"\n✅ Réponse finale:\n{result}\n")

        except KeyboardInterrupt:
            print("\n\n⚠️  Interruption détectée. Au revoir!\n")
            break

        except Exception as e:
            print(f"\n❌ Erreur: {str(e)}")
            print("Veuillez reformuler votre question ou contactez le support.\n")


if __name__ == '__main__':
    main()
