"""
Administrative Agent for Moving/Delivery Company

This agent is specialized for managing administrative tasks in a moving and delivery business.
It has access to the following tools:
- AppointmentScheduler: Schedule, view, and manage moving/delivery appointments
- QuoteCalculator: Calculate quotes for moving services
- CustomerDatabase: Manage customer information
- InventoryTracker: Track vehicles, equipment, and supplies
- InvoiceGenerator: Generate and manage invoices
- PythonREPL: Execute Python code for calculations and data analysis
"""

from llm_agents import Agent, ChatLLM, PythonREPLTool
from llm_agents.tools.appointment_scheduler import AppointmentSchedulerTool
from llm_agents.tools.quote_calculator import QuoteCalculatorTool
from llm_agents.tools.customer_database import CustomerDatabaseTool
from llm_agents.tools.inventory_tracker import InventoryTrackerTool
from llm_agents.tools.invoice_generator import InvoiceGeneratorTool


def print_welcome():
    """Print welcome message"""
    print("=" * 70)
    print(" " * 15 + "ADMINISTRATIVE AGENT")
    print(" " * 10 + "Moving & Delivery Company Assistant")
    print("=" * 70)
    print("\nAvailable capabilities:")
    print("  📅 Appointment Scheduling - Schedule and manage moving appointments")
    print("  💰 Quote Calculator - Generate price quotes for services")
    print("  👥 Customer Database - Manage customer information")
    print("  📦 Inventory Tracker - Track vehicles, equipment, and supplies")
    print("  🧾 Invoice Generator - Create and manage invoices")
    print("  🐍 Python REPL - Perform calculations and data analysis")
    print("\n" + "=" * 70)
    print("\nExample queries:")
    print("  - Schedule an appointment for Jean Dupont on 2025-12-15 at 10:00")
    print("  - Calculate a quote for a 30km local move with 15m³ of items")
    print("  - Add a new customer named Marie Martin")
    print("  - Check available vehicles in inventory")
    print("  - Generate an invoice for customer delivery service")
    print("  - List all pending appointments")
    print("\n" + "=" * 70 + "\n")


def main():
    """Run the administrative agent"""
    print_welcome()

    # Initialize the agent with administrative tools
    agent = Agent(
        llm=ChatLLM(),
        tools=[
            AppointmentSchedulerTool(),
            QuoteCalculatorTool(),
            CustomerDatabaseTool(),
            InventoryTrackerTool(),
            InvoiceGeneratorTool(),
            PythonREPLTool()
        ],
        max_loops=20  # Allow more loops for complex administrative tasks
    )

    # Get user input
    print("Enter your administrative task or question (or 'quit' to exit):")
    prompt = input("> ")

    if prompt.lower() in ['quit', 'exit', 'q']:
        print("\nGoodbye!")
        return

    # Run the agent
    try:
        print("\nProcessing your request...\n")
        result = agent.run(prompt)

        print("\n" + "=" * 70)
        print("FINAL ANSWER:")
        print("=" * 70)
        print(result)
        print("=" * 70 + "\n")

    except Exception as e:
        print(f"\nError: {str(e)}")
        print("Please try rephrasing your request or check the input format.\n")


if __name__ == '__main__':
    main()
