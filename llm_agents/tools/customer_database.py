import json
from datetime import datetime
from typing import Dict, List
from llm_agents.tools.base import ToolInterface


class CustomerDatabaseTool(ToolInterface):
    """
    Tool for managing customer information for a moving/delivery company.
    Supports adding, updating, searching, and viewing customer records.
    """

    name: str = "CustomerDatabase"
    description: str = (
        "Manages customer information database. "
        "Can add new customers, update existing records, search customers, and view customer details. "
        "Input should be a JSON string with 'action' key: "
        "- add: {action: 'add', name: str, email: str, phone: str, address: str, notes: str (optional)} "
        "- update: {action: 'update', customer_id: int, field: str, value: str} "
        "- search: {action: 'search', query: str} (searches by name, email, or phone) "
        "- view: {action: 'view', customer_id: int} "
        "- list: {action: 'list'}"
    )

    # In-memory storage for customers
    customers: Dict[int, Dict] = {}
    next_id: int = 1

    def use(self, input_text: str) -> str:
        try:
            input_data = json.loads(input_text)
            action = input_data.get('action', '').lower()

            if action == 'add':
                return self._add_customer(input_data)
            elif action == 'update':
                return self._update_customer(input_data)
            elif action == 'search':
                return self._search_customers(input_data)
            elif action == 'view':
                return self._view_customer(input_data)
            elif action == 'list':
                return self._list_customers()
            else:
                return f"Unknown action: {action}. Available actions: add, update, search, view, list"

        except json.JSONDecodeError:
            return "Error: Input must be valid JSON"
        except Exception as e:
            return f"Error: {str(e)}"

    def _add_customer(self, data: Dict) -> str:
        """Add a new customer to the database"""
        required_fields = ['name', 'phone']
        missing_fields = [f for f in required_fields if f not in data]

        if missing_fields:
            return f"Error: Missing required fields: {', '.join(missing_fields)}"

        customer_id = self.next_id
        customer = {
            'id': customer_id,
            'name': data['name'],
            'email': data.get('email', ''),
            'phone': data['phone'],
            'address': data.get('address', ''),
            'notes': data.get('notes', ''),
            'created_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'updated_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'total_jobs': 0,
            'status': 'active'
        }

        self.customers[customer_id] = customer
        self.next_id += 1

        return (
            f"Customer added successfully!\n"
            f"Customer ID: {customer_id}\n"
            f"Name: {customer['name']}\n"
            f"Phone: {customer['phone']}\n"
            f"Email: {customer['email']}\n"
            f"Address: {customer['address']}"
        )

    def _update_customer(self, data: Dict) -> str:
        """Update customer information"""
        customer_id = data.get('customer_id')
        field = data.get('field')
        value = data.get('value')

        if customer_id is None:
            return "Error: customer_id is required"

        if field is None or value is None:
            return "Error: Both field and value are required"

        if customer_id not in self.customers:
            return f"Error: Customer {customer_id} not found"

        allowed_fields = ['name', 'email', 'phone', 'address', 'notes', 'status']
        if field not in allowed_fields:
            return f"Error: Invalid field. Allowed fields: {', '.join(allowed_fields)}"

        customer = self.customers[customer_id]
        old_value = customer[field]
        customer[field] = value
        customer['updated_at'] = datetime.now().strftime('%Y-%m-%d %H:%M:%S')

        return (
            f"Customer {customer_id} updated successfully.\n"
            f"Field: {field}\n"
            f"Old value: {old_value}\n"
            f"New value: {value}"
        )

    def _search_customers(self, data: Dict) -> str:
        """Search customers by name, email, or phone"""
        query = data.get('query', '').lower()

        if not query:
            return "Error: search query is required"

        results = []
        for customer in self.customers.values():
            if (query in customer['name'].lower() or
                query in customer['email'].lower() or
                query in customer['phone'].lower() or
                query in customer['address'].lower()):
                results.append(customer)

        if not results:
            return f"No customers found matching '{query}'"

        output = f"Found {len(results)} customer(s):\n" + "=" * 60 + "\n\n"
        for customer in results:
            output += (
                f"ID: {customer['id']} | {customer['name']}\n"
                f"Phone: {customer['phone']}\n"
                f"Email: {customer['email']}\n"
                f"Address: {customer['address']}\n"
                f"Status: {customer['status']}\n"
                f"Total Jobs: {customer['total_jobs']}\n"
                f"{'-' * 60}\n"
            )

        return output

    def _view_customer(self, data: Dict) -> str:
        """View detailed customer information"""
        customer_id = data.get('customer_id')

        if customer_id is None:
            return "Error: customer_id is required"

        if customer_id not in self.customers:
            return f"Error: Customer {customer_id} not found"

        customer = self.customers[customer_id]

        return (
            "=" * 60 + "\n"
            f"CUSTOMER DETAILS - ID: {customer['id']}\n"
            "=" * 60 + "\n"
            f"Name: {customer['name']}\n"
            f"Email: {customer['email']}\n"
            f"Phone: {customer['phone']}\n"
            f"Address: {customer['address']}\n"
            f"Status: {customer['status']}\n"
            f"Total Jobs: {customer['total_jobs']}\n"
            f"Notes: {customer['notes']}\n"
            f"Created: {customer['created_at']}\n"
            f"Last Updated: {customer['updated_at']}\n"
            "=" * 60
        )

    def _list_customers(self) -> str:
        """List all customers"""
        if not self.customers:
            return "No customers in database."

        active_customers = [c for c in self.customers.values() if c['status'] == 'active']
        inactive_customers = [c for c in self.customers.values() if c['status'] != 'active']

        output = f"Total Customers: {len(self.customers)}\n"
        output += f"Active: {len(active_customers)} | Inactive: {len(inactive_customers)}\n"
        output += "=" * 60 + "\n\n"

        if active_customers:
            output += "ACTIVE CUSTOMERS:\n" + "-" * 60 + "\n"
            for customer in sorted(active_customers, key=lambda x: x['name']):
                output += (
                    f"ID: {customer['id']} | {customer['name']}\n"
                    f"Phone: {customer['phone']} | Jobs: {customer['total_jobs']}\n"
                    f"{'-' * 60}\n"
                )

        if inactive_customers:
            output += "\nINACTIVE CUSTOMERS:\n" + "-" * 60 + "\n"
            for customer in sorted(inactive_customers, key=lambda x: x['name']):
                output += (
                    f"ID: {customer['id']} | {customer['name']}\n"
                    f"Phone: {customer['phone']} | Status: {customer['status']}\n"
                    f"{'-' * 60}\n"
                )

        return output
