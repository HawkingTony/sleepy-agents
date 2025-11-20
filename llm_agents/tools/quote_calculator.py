import json
from typing import Dict
from llm_agents.tools.base import ToolInterface


class QuoteCalculatorTool(ToolInterface):
    """
    Tool for calculating moving and delivery quotes.
    Calculates costs based on distance, volume, service type, and additional services.
    """

    name: str = "QuoteCalculator"
    description: str = (
        "Calculates quotes for moving and delivery services. "
        "Input should be a JSON string with: "
        "{distance_km: float, volume_m3: float (optional), service_type: str (local/longdistance/express), "
        "additional_services: list (optional, e.g., ['packing', 'storage', 'assembly', 'insurance']), "
        "floors: int (optional, number of floors to carry items), heavy_items: bool (optional)}"
    )

    # Pricing structure
    BASE_RATES = {
        'local': 80.0,           # Base rate for local moves (< 50 km)
        'longdistance': 150.0,   # Base rate for long distance moves
        'express': 200.0         # Base rate for express/same-day service
    }

    DISTANCE_RATE = {
        'local': 1.5,            # Per km
        'longdistance': 2.0,     # Per km
        'express': 3.0           # Per km
    }

    VOLUME_RATE = 25.0           # Per cubic meter
    FLOOR_CHARGE = 30.0          # Per floor beyond ground floor
    HEAVY_ITEMS_SURCHARGE = 100.0

    ADDITIONAL_SERVICES = {
        'packing': 150.0,
        'unpacking': 100.0,
        'storage': 50.0,         # Per day
        'assembly': 80.0,
        'disassembly': 80.0,
        'insurance': 75.0,
        'cleaning': 120.0
    }

    def use(self, input_text: str) -> str:
        try:
            input_data = json.loads(input_text)
            return self._calculate_quote(input_data)

        except json.JSONDecodeError:
            return "Error: Input must be valid JSON"
        except Exception as e:
            return f"Error: {str(e)}"

    def _calculate_quote(self, data: Dict) -> str:
        """Calculate a detailed quote"""
        # Validate required fields
        if 'distance_km' not in data:
            return "Error: distance_km is required"

        if 'service_type' not in data:
            return "Error: service_type is required (local/longdistance/express)"

        distance = float(data['distance_km'])
        service_type = data['service_type'].lower()

        if service_type not in self.BASE_RATES:
            return f"Error: Invalid service_type. Must be one of: {', '.join(self.BASE_RATES.keys())}"

        # Calculate base cost
        base_rate = self.BASE_RATES[service_type]
        distance_cost = distance * self.DISTANCE_RATE[service_type]

        # Calculate volume cost
        volume = float(data.get('volume_m3', 0))
        volume_cost = volume * self.VOLUME_RATE

        # Calculate floor charge
        floors = int(data.get('floors', 0))
        floor_cost = max(0, floors - 1) * self.FLOOR_CHARGE

        # Heavy items surcharge
        heavy_items = data.get('heavy_items', False)
        heavy_cost = self.HEAVY_ITEMS_SURCHARGE if heavy_items else 0

        # Calculate additional services
        additional_services = data.get('additional_services', [])
        additional_cost = 0
        additional_breakdown = []

        for service in additional_services:
            service_lower = service.lower()
            if service_lower in self.ADDITIONAL_SERVICES:
                cost = self.ADDITIONAL_SERVICES[service_lower]
                additional_cost += cost
                additional_breakdown.append(f"  - {service.capitalize()}: ${cost:.2f}")
            else:
                additional_breakdown.append(f"  - {service}: Not available")

        # Calculate totals
        subtotal = base_rate + distance_cost + volume_cost + floor_cost + heavy_cost + additional_cost
        tax_rate = 0.13  # 13% tax (adjust as needed)
        tax = subtotal * tax_rate
        total = subtotal + tax

        # Build detailed quote
        quote = "=" * 60 + "\n"
        quote += "MOVING/DELIVERY QUOTE\n"
        quote += "=" * 60 + "\n\n"

        quote += "SERVICE DETAILS:\n"
        quote += f"  Service Type: {service_type.capitalize()}\n"
        quote += f"  Distance: {distance} km\n"
        if volume > 0:
            quote += f"  Volume: {volume} m³\n"
        if floors > 0:
            quote += f"  Floors: {floors}\n"
        if heavy_items:
            quote += f"  Heavy Items: Yes\n"
        quote += "\n"

        quote += "COST BREAKDOWN:\n"
        quote += f"  Base Rate ({service_type}): ${base_rate:.2f}\n"
        quote += f"  Distance ({distance} km × ${self.DISTANCE_RATE[service_type]}/km): ${distance_cost:.2f}\n"

        if volume_cost > 0:
            quote += f"  Volume ({volume} m³ × ${self.VOLUME_RATE}/m³): ${volume_cost:.2f}\n"

        if floor_cost > 0:
            quote += f"  Floor Charge ({floors-1} floors × ${self.FLOOR_CHARGE}): ${floor_cost:.2f}\n"

        if heavy_cost > 0:
            quote += f"  Heavy Items Surcharge: ${heavy_cost:.2f}\n"

        if additional_breakdown:
            quote += "\nADDITIONAL SERVICES:\n"
            quote += "\n".join(additional_breakdown) + "\n"

        quote += "\n" + "-" * 60 + "\n"
        quote += f"  Subtotal: ${subtotal:.2f}\n"
        quote += f"  Tax ({tax_rate*100:.0f}%): ${tax:.2f}\n"
        quote += "=" * 60 + "\n"
        quote += f"  TOTAL: ${total:.2f}\n"
        quote += "=" * 60 + "\n\n"

        quote += "Note: This is an estimate. Final price may vary based on actual conditions.\n"
        quote += "Quote valid for 30 days from date of issue.\n"

        return quote

    def list_services(self) -> str:
        """List all available additional services"""
        services = "Available Additional Services:\n"
        for service, cost in self.ADDITIONAL_SERVICES.items():
            services += f"  - {service.capitalize()}: ${cost:.2f}\n"
        return services
