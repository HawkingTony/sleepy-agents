import json
from datetime import datetime, timedelta
from typing import Dict, List
from llm_agents.tools.base import ToolInterface


class AppointmentSchedulerTool(ToolInterface):
    """
    Tool for managing moving/delivery appointments.
    Supports scheduling, viewing, and canceling appointments.
    """

    name: str = "AppointmentScheduler"
    description: str = (
        "Manages appointments for moving and delivery services. "
        "Can schedule new appointments, view existing ones, cancel appointments, and check availability. "
        "Input should be a JSON string with 'action' key (schedule/view/cancel/check_availability) "
        "and relevant parameters: "
        "- schedule: {action: 'schedule', customer_name: str, date: 'YYYY-MM-DD', time: 'HH:MM', service_type: str, address: str, phone: str} "
        "- view: {action: 'view', date: 'YYYY-MM-DD' (optional)} "
        "- cancel: {action: 'cancel', appointment_id: int} "
        "- check_availability: {action: 'check_availability', date: 'YYYY-MM-DD'}"
    )

    # In-memory storage for appointments
    appointments: Dict[int, Dict] = {}
    next_id: int = 1

    def use(self, input_text: str) -> str:
        try:
            input_data = json.loads(input_text)
            action = input_data.get('action', '').lower()

            if action == 'schedule':
                return self._schedule_appointment(input_data)
            elif action == 'view':
                return self._view_appointments(input_data)
            elif action == 'cancel':
                return self._cancel_appointment(input_data)
            elif action == 'check_availability':
                return self._check_availability(input_data)
            else:
                return f"Unknown action: {action}. Available actions: schedule, view, cancel, check_availability"

        except json.JSONDecodeError:
            return "Error: Input must be valid JSON"
        except Exception as e:
            return f"Error: {str(e)}"

    def _schedule_appointment(self, data: Dict) -> str:
        """Schedule a new appointment"""
        required_fields = ['customer_name', 'date', 'time', 'service_type', 'address']
        missing_fields = [f for f in required_fields if f not in data]

        if missing_fields:
            return f"Error: Missing required fields: {', '.join(missing_fields)}"

        appointment_id = self.next_id
        appointment = {
            'id': appointment_id,
            'customer_name': data['customer_name'],
            'date': data['date'],
            'time': data['time'],
            'service_type': data['service_type'],
            'address': data['address'],
            'phone': data.get('phone', 'N/A'),
            'notes': data.get('notes', ''),
            'status': 'scheduled',
            'created_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        }

        self.appointments[appointment_id] = appointment
        self.next_id += 1

        return (
            f"Appointment scheduled successfully!\n"
            f"Appointment ID: {appointment_id}\n"
            f"Customer: {data['customer_name']}\n"
            f"Service: {data['service_type']}\n"
            f"Date & Time: {data['date']} at {data['time']}\n"
            f"Address: {data['address']}\n"
            f"Phone: {appointment['phone']}"
        )

    def _view_appointments(self, data: Dict) -> str:
        """View appointments, optionally filtered by date"""
        if not self.appointments:
            return "No appointments scheduled."

        date_filter = data.get('date')
        filtered_appointments = []

        for apt in self.appointments.values():
            if date_filter and apt['date'] != date_filter:
                continue
            if apt['status'] != 'cancelled':
                filtered_appointments.append(apt)

        if not filtered_appointments:
            if date_filter:
                return f"No appointments found for {date_filter}."
            return "No active appointments."

        result = "Scheduled Appointments:\n" + "="*50 + "\n"
        for apt in sorted(filtered_appointments, key=lambda x: (x['date'], x['time'])):
            result += (
                f"\nID: {apt['id']} | {apt['date']} at {apt['time']}\n"
                f"Customer: {apt['customer_name']}\n"
                f"Service: {apt['service_type']}\n"
                f"Address: {apt['address']}\n"
                f"Phone: {apt['phone']}\n"
                f"Status: {apt['status']}\n"
                f"{'-'*50}\n"
            )

        return result

    def _cancel_appointment(self, data: Dict) -> str:
        """Cancel an appointment"""
        appointment_id = data.get('appointment_id')

        if appointment_id is None:
            return "Error: appointment_id is required"

        if appointment_id not in self.appointments:
            return f"Error: Appointment {appointment_id} not found"

        appointment = self.appointments[appointment_id]
        if appointment['status'] == 'cancelled':
            return f"Appointment {appointment_id} is already cancelled"

        appointment['status'] = 'cancelled'
        appointment['cancelled_at'] = datetime.now().strftime('%Y-%m-%d %H:%M:%S')

        return (
            f"Appointment {appointment_id} cancelled successfully.\n"
            f"Customer: {appointment['customer_name']}\n"
            f"Date: {appointment['date']} at {appointment['time']}"
        )

    def _check_availability(self, data: Dict) -> str:
        """Check availability for a given date"""
        date = data.get('date')
        if not date:
            return "Error: date is required (format: YYYY-MM-DD)"

        # Standard business hours: 8 AM to 6 PM
        business_hours = [f"{h:02d}:00" for h in range(8, 18)]

        # Get booked times for the date
        booked_times = set()
        for apt in self.appointments.values():
            if apt['date'] == date and apt['status'] == 'scheduled':
                booked_times.add(apt['time'])

        available_times = [time for time in business_hours if time not in booked_times]

        if not available_times:
            return f"No available time slots for {date}."

        return (
            f"Available time slots for {date}:\n"
            f"{', '.join(available_times)}\n"
            f"Total available: {len(available_times)} slots"
        )
