import json
from datetime import datetime
from typing import Dict
from llm_agents.tools.base import ToolInterface


class InventoryTrackerTool(ToolInterface):
    """
    Tool for tracking moving equipment, vehicles, and supplies inventory.
    Manages equipment status, maintenance, and availability.
    """

    name: str = "InventoryTracker"
    description: str = (
        "Tracks moving equipment, vehicles, and supplies inventory. "
        "Can add items, update status, check availability, and view maintenance records. "
        "Input should be a JSON string with 'action' key: "
        "- add: {action: 'add', item_type: str (vehicle/equipment/supply), name: str, quantity: int (for supplies), status: str (optional)} "
        "- update_status: {action: 'update_status', item_id: int, status: str (available/in_use/maintenance/retired)} "
        "- check_availability: {action: 'check_availability', item_type: str (optional)} "
        "- add_maintenance: {action: 'add_maintenance', item_id: int, description: str, cost: float (optional)} "
        "- view: {action: 'view', item_id: int} "
        "- list: {action: 'list', item_type: str (optional)}"
    )

    # In-memory storage
    inventory: Dict[int, Dict] = {}
    next_id: int = 1

    def use(self, input_text: str) -> str:
        try:
            input_data = json.loads(input_text)
            action = input_data.get('action', '').lower()

            if action == 'add':
                return self._add_item(input_data)
            elif action == 'update_status':
                return self._update_status(input_data)
            elif action == 'check_availability':
                return self._check_availability(input_data)
            elif action == 'add_maintenance':
                return self._add_maintenance(input_data)
            elif action == 'view':
                return self._view_item(input_data)
            elif action == 'list':
                return self._list_inventory(input_data)
            else:
                return f"Unknown action: {action}. Available actions: add, update_status, check_availability, add_maintenance, view, list"

        except json.JSONDecodeError:
            return "Error: Input must be valid JSON"
        except Exception as e:
            return f"Error: {str(e)}"

    def _add_item(self, data: Dict) -> str:
        """Add new item to inventory"""
        required_fields = ['item_type', 'name']
        missing_fields = [f for f in required_fields if f not in data]

        if missing_fields:
            return f"Error: Missing required fields: {', '.join(missing_fields)}"

        item_type = data['item_type'].lower()
        valid_types = ['vehicle', 'equipment', 'supply']

        if item_type not in valid_types:
            return f"Error: Invalid item_type. Must be one of: {', '.join(valid_types)}"

        item_id = self.next_id
        item = {
            'id': item_id,
            'item_type': item_type,
            'name': data['name'],
            'quantity': data.get('quantity', 1),
            'status': data.get('status', 'available'),
            'acquisition_date': data.get('acquisition_date', datetime.now().strftime('%Y-%m-%d')),
            'last_maintenance': data.get('last_maintenance', 'N/A'),
            'maintenance_records': [],
            'notes': data.get('notes', ''),
            'created_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        }

        # Add type-specific fields
        if item_type == 'vehicle':
            item['license_plate'] = data.get('license_plate', '')
            item['capacity_m3'] = data.get('capacity_m3', 0)
            item['mileage'] = data.get('mileage', 0)

        self.inventory[item_id] = item
        self.next_id += 1

        result = (
            f"Item added to inventory!\n"
            f"Item ID: {item_id}\n"
            f"Type: {item_type.capitalize()}\n"
            f"Name: {item['name']}\n"
            f"Status: {item['status']}\n"
        )

        if item_type == 'vehicle':
            result += f"License Plate: {item.get('license_plate', 'N/A')}\n"
            result += f"Capacity: {item.get('capacity_m3', 0)} m³\n"
        elif item_type == 'supply':
            result += f"Quantity: {item['quantity']}\n"

        return result

    def _update_status(self, data: Dict) -> str:
        """Update item status"""
        item_id = data.get('item_id')
        new_status = data.get('status', '').lower()

        if item_id is None:
            return "Error: item_id is required"

        valid_statuses = ['available', 'in_use', 'maintenance', 'retired']
        if new_status not in valid_statuses:
            return f"Error: Invalid status. Must be one of: {', '.join(valid_statuses)}"

        if item_id not in self.inventory:
            return f"Error: Item {item_id} not found"

        item = self.inventory[item_id]
        old_status = item['status']
        item['status'] = new_status
        item['status_updated_at'] = datetime.now().strftime('%Y-%m-%d %H:%M:%S')

        return (
            f"Item {item_id} status updated.\n"
            f"Name: {item['name']}\n"
            f"Old Status: {old_status}\n"
            f"New Status: {new_status}"
        )

    def _check_availability(self, data: Dict) -> str:
        """Check available items"""
        item_type = data.get('item_type', '').lower() if data.get('item_type') else None

        available_items = []
        for item in self.inventory.values():
            if item['status'] == 'available':
                if item_type is None or item['item_type'] == item_type:
                    available_items.append(item)

        if not available_items:
            filter_text = f" of type '{item_type}'" if item_type else ""
            return f"No available items{filter_text} found."

        output = f"Available Items{' (' + item_type + ')' if item_type else ''}:\n"
        output += "=" * 60 + "\n\n"

        # Group by type
        by_type = {}
        for item in available_items:
            if item['item_type'] not in by_type:
                by_type[item['item_type']] = []
            by_type[item['item_type']].append(item)

        for itype, items in by_type.items():
            output += f"{itype.upper()}S:\n"
            for item in items:
                output += f"  ID: {item['id']} - {item['name']}"
                if itype == 'vehicle':
                    output += f" | {item.get('license_plate', 'N/A')} | {item.get('capacity_m3', 0)} m³"
                elif itype == 'supply':
                    output += f" | Qty: {item['quantity']}"
                output += "\n"
            output += "\n"

        return output

    def _add_maintenance(self, data: Dict) -> str:
        """Add maintenance record"""
        item_id = data.get('item_id')
        description = data.get('description')

        if item_id is None or description is None:
            return "Error: item_id and description are required"

        if item_id not in self.inventory:
            return f"Error: Item {item_id} not found"

        item = self.inventory[item_id]

        maintenance_record = {
            'date': datetime.now().strftime('%Y-%m-%d'),
            'description': description,
            'cost': data.get('cost', 0.0),
            'performed_by': data.get('performed_by', 'N/A')
        }

        item['maintenance_records'].append(maintenance_record)
        item['last_maintenance'] = maintenance_record['date']

        return (
            f"Maintenance record added for item {item_id}.\n"
            f"Item: {item['name']}\n"
            f"Date: {maintenance_record['date']}\n"
            f"Description: {description}\n"
            f"Cost: ${maintenance_record['cost']:.2f}"
        )

    def _view_item(self, data: Dict) -> str:
        """View detailed item information"""
        item_id = data.get('item_id')

        if item_id is None:
            return "Error: item_id is required"

        if item_id not in self.inventory:
            return f"Error: Item {item_id} not found"

        item = self.inventory[item_id]

        output = "=" * 60 + "\n"
        output += f"ITEM DETAILS - ID: {item['id']}\n"
        output += "=" * 60 + "\n"
        output += f"Type: {item['item_type'].capitalize()}\n"
        output += f"Name: {item['name']}\n"
        output += f"Status: {item['status']}\n"

        if item['item_type'] == 'vehicle':
            output += f"License Plate: {item.get('license_plate', 'N/A')}\n"
            output += f"Capacity: {item.get('capacity_m3', 0)} m³\n"
            output += f"Mileage: {item.get('mileage', 0)} km\n"
        elif item['item_type'] == 'supply':
            output += f"Quantity: {item['quantity']}\n"

        output += f"Acquisition Date: {item['acquisition_date']}\n"
        output += f"Last Maintenance: {item['last_maintenance']}\n"
        output += f"Notes: {item['notes']}\n"

        if item['maintenance_records']:
            output += f"\nMAINTENANCE HISTORY ({len(item['maintenance_records'])} records):\n"
            output += "-" * 60 + "\n"
            for record in item['maintenance_records'][-5:]:  # Show last 5
                output += f"{record['date']}: {record['description']}\n"
                output += f"  Cost: ${record['cost']:.2f} | By: {record['performed_by']}\n"

        output += "=" * 60

        return output

    def _list_inventory(self, data: Dict) -> str:
        """List all inventory items"""
        if not self.inventory:
            return "Inventory is empty."

        item_type = data.get('item_type', '').lower() if data.get('item_type') else None

        items = list(self.inventory.values())
        if item_type:
            items = [i for i in items if i['item_type'] == item_type]

        if not items:
            return f"No items found{' of type ' + item_type if item_type else ''}."

        # Count by status
        status_counts = {}
        for item in items:
            status = item['status']
            status_counts[status] = status_counts.get(status, 0) + 1

        output = f"Total Items: {len(items)}\n"
        output += f"Status: {' | '.join([f'{k.capitalize()}: {v}' for k, v in status_counts.items()])}\n"
        output += "=" * 60 + "\n\n"

        # Group by type and status
        for status in ['available', 'in_use', 'maintenance', 'retired']:
            status_items = [i for i in items if i['status'] == status]
            if status_items:
                output += f"{status.upper()} ITEMS:\n" + "-" * 60 + "\n"
                for item in sorted(status_items, key=lambda x: x['item_type']):
                    output += f"ID: {item['id']} | {item['item_type'].capitalize()}: {item['name']}"
                    if item['item_type'] == 'supply':
                        output += f" (Qty: {item['quantity']})"
                    output += "\n"
                output += "\n"

        return output
