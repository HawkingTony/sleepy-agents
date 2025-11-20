import json
from datetime import datetime, timedelta
from typing import Dict, List
from llm_agents.tools.base import ToolInterface


class InvoiceGeneratorTool(ToolInterface):
    """
    Tool for generating and managing invoices for moving/delivery services.
    Creates detailed invoices with line items, taxes, and payment terms.
    """

    name: str = "InvoiceGenerator"
    description: str = (
        "Generates and manages invoices for moving and delivery services. "
        "Input should be a JSON string with 'action' key: "
        "- create: {action: 'create', customer_name: str, customer_address: str, customer_email: str, "
        "line_items: [{description: str, quantity: int, unit_price: float}], payment_terms: str (optional)} "
        "- view: {action: 'view', invoice_id: int} "
        "- mark_paid: {action: 'mark_paid', invoice_id: int, payment_method: str, payment_date: str (optional)} "
        "- list: {action: 'list', status: str (optional: pending/paid/overdue)}"
    )

    # In-memory storage
    invoices: Dict[int, Dict] = {}
    next_id: int = 1000  # Start invoice numbers at 1000

    def use(self, input_text: str) -> str:
        try:
            input_data = json.loads(input_text)
            action = input_data.get('action', '').lower()

            if action == 'create':
                return self._create_invoice(input_data)
            elif action == 'view':
                return self._view_invoice(input_data)
            elif action == 'mark_paid':
                return self._mark_paid(input_data)
            elif action == 'list':
                return self._list_invoices(input_data)
            else:
                return f"Unknown action: {action}. Available actions: create, view, mark_paid, list"

        except json.JSONDecodeError:
            return "Error: Input must be valid JSON"
        except Exception as e:
            return f"Error: {str(e)}"

    def _create_invoice(self, data: Dict) -> str:
        """Create a new invoice"""
        required_fields = ['customer_name', 'line_items']
        missing_fields = [f for f in required_fields if f not in data]

        if missing_fields:
            return f"Error: Missing required fields: {', '.join(missing_fields)}"

        line_items = data['line_items']
        if not isinstance(line_items, list) or len(line_items) == 0:
            return "Error: line_items must be a non-empty list"

        # Validate line items
        for i, item in enumerate(line_items):
            required_item_fields = ['description', 'quantity', 'unit_price']
            missing = [f for f in required_item_fields if f not in item]
            if missing:
                return f"Error: Line item {i} missing fields: {', '.join(missing)}"

        invoice_id = self.next_id
        invoice_date = datetime.now()
        due_date = invoice_date + timedelta(days=30)  # Default 30 days

        # Calculate totals
        subtotal = 0
        processed_items = []
        for item in line_items:
            quantity = float(item['quantity'])
            unit_price = float(item['unit_price'])
            line_total = quantity * unit_price
            subtotal += line_total

            processed_items.append({
                'description': item['description'],
                'quantity': quantity,
                'unit_price': unit_price,
                'total': line_total
            })

        tax_rate = 0.13  # 13% tax
        tax_amount = subtotal * tax_rate
        total_amount = subtotal + tax_amount

        invoice = {
            'invoice_id': invoice_id,
            'invoice_number': f"INV-{invoice_id}",
            'customer_name': data['customer_name'],
            'customer_address': data.get('customer_address', ''),
            'customer_email': data.get('customer_email', ''),
            'customer_phone': data.get('customer_phone', ''),
            'invoice_date': invoice_date.strftime('%Y-%m-%d'),
            'due_date': due_date.strftime('%Y-%m-%d'),
            'line_items': processed_items,
            'subtotal': subtotal,
            'tax_rate': tax_rate,
            'tax_amount': tax_amount,
            'total_amount': total_amount,
            'payment_terms': data.get('payment_terms', 'Net 30'),
            'status': 'pending',
            'notes': data.get('notes', ''),
            'created_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        }

        self.invoices[invoice_id] = invoice
        self.next_id += 1

        return self._format_invoice(invoice) + "\n\nInvoice created successfully!"

    def _format_invoice(self, invoice: Dict) -> str:
        """Format invoice for display"""
        output = "=" * 70 + "\n"
        output += "                            INVOICE\n"
        output += "=" * 70 + "\n\n"

        output += "MOVING & DELIVERY SERVICES\n"
        output += "123 Business Street, City, State, ZIP\n"
        output += "Phone: (555) 123-4567 | Email: billing@movingco.com\n"
        output += "-" * 70 + "\n\n"

        output += f"Invoice Number: {invoice['invoice_number']}\n"
        output += f"Invoice Date: {invoice['invoice_date']}\n"
        output += f"Due Date: {invoice['due_date']}\n"
        output += f"Payment Terms: {invoice['payment_terms']}\n"
        output += f"Status: {invoice['status'].upper()}\n\n"

        output += "BILL TO:\n"
        output += f"{invoice['customer_name']}\n"
        if invoice['customer_address']:
            output += f"{invoice['customer_address']}\n"
        if invoice['customer_email']:
            output += f"Email: {invoice['customer_email']}\n"
        if invoice.get('customer_phone'):
            output += f"Phone: {invoice['customer_phone']}\n"

        output += "\n" + "=" * 70 + "\n"
        output += f"{'DESCRIPTION':<35} {'QTY':>8} {'UNIT PRICE':>12} {'TOTAL':>12}\n"
        output += "-" * 70 + "\n"

        for item in invoice['line_items']:
            output += f"{item['description']:<35} {item['quantity']:>8.2f} "
            output += f"${item['unit_price']:>11.2f} ${item['total']:>11.2f}\n"

        output += "=" * 70 + "\n"
        output += f"{'SUBTOTAL:':>58} ${invoice['subtotal']:>11.2f}\n"
        output += f"{'TAX (' + str(int(invoice['tax_rate']*100)) + '%):':>58} ${invoice['tax_amount']:>11.2f}\n"
        output += "=" * 70 + "\n"
        output += f"{'TOTAL AMOUNT DUE:':>58} ${invoice['total_amount']:>11.2f}\n"
        output += "=" * 70 + "\n"

        if invoice['notes']:
            output += f"\nNotes: {invoice['notes']}\n"

        output += "\nPayment Options:\n"
        output += "- Cash, Check, Credit Card, Bank Transfer\n"
        output += "- Make checks payable to: Moving & Delivery Services\n"

        if invoice['status'] == 'paid':
            output += f"\n*** PAID *** {invoice.get('payment_date', '')} via {invoice.get('payment_method', 'N/A')}\n"

        output += "\nThank you for your business!\n"

        return output

    def _view_invoice(self, data: Dict) -> str:
        """View an invoice"""
        invoice_id = data.get('invoice_id')

        if invoice_id is None:
            return "Error: invoice_id is required"

        if invoice_id not in self.invoices:
            return f"Error: Invoice {invoice_id} not found"

        return self._format_invoice(self.invoices[invoice_id])

    def _mark_paid(self, data: Dict) -> str:
        """Mark invoice as paid"""
        invoice_id = data.get('invoice_id')
        payment_method = data.get('payment_method', 'Not specified')
        payment_date = data.get('payment_date', datetime.now().strftime('%Y-%m-%d'))

        if invoice_id is None:
            return "Error: invoice_id is required"

        if invoice_id not in self.invoices:
            return f"Error: Invoice {invoice_id} not found"

        invoice = self.invoices[invoice_id]

        if invoice['status'] == 'paid':
            return f"Invoice {invoice['invoice_number']} is already marked as paid."

        invoice['status'] = 'paid'
        invoice['payment_date'] = payment_date
        invoice['payment_method'] = payment_method
        invoice['paid_at'] = datetime.now().strftime('%Y-%m-%d %H:%M:%S')

        return (
            f"Invoice {invoice['invoice_number']} marked as PAID.\n"
            f"Amount: ${invoice['total_amount']:.2f}\n"
            f"Payment Date: {payment_date}\n"
            f"Payment Method: {payment_method}"
        )

    def _list_invoices(self, data: Dict) -> str:
        """List all invoices"""
        if not self.invoices:
            return "No invoices found."

        status_filter = data.get('status', '').lower() if data.get('status') else None

        # Update overdue status
        today = datetime.now().date()
        for invoice in self.invoices.values():
            if invoice['status'] == 'pending':
                due_date = datetime.strptime(invoice['due_date'], '%Y-%m-%d').date()
                if due_date < today:
                    invoice['status'] = 'overdue'

        invoices_list = list(self.invoices.values())

        if status_filter:
            if status_filter not in ['pending', 'paid', 'overdue']:
                return "Error: Invalid status. Must be one of: pending, paid, overdue"
            invoices_list = [inv for inv in invoices_list if inv['status'] == status_filter]

        if not invoices_list:
            return f"No invoices found{' with status: ' + status_filter if status_filter else ''}."

        # Calculate totals
        total_pending = sum(inv['total_amount'] for inv in invoices_list if inv['status'] in ['pending', 'overdue'])
        total_paid = sum(inv['total_amount'] for inv in invoices_list if inv['status'] == 'paid')

        output = f"Total Invoices: {len(invoices_list)}\n"
        output += f"Total Pending/Overdue: ${total_pending:.2f}\n"
        output += f"Total Paid: ${total_paid:.2f}\n"
        output += "=" * 70 + "\n\n"

        # Group by status
        for status in ['overdue', 'pending', 'paid']:
            status_invoices = [inv for inv in invoices_list if inv['status'] == status]
            if status_invoices:
                output += f"{status.upper()} INVOICES:\n" + "-" * 70 + "\n"
                for inv in sorted(status_invoices, key=lambda x: x['invoice_date'], reverse=True):
                    output += (
                        f"{inv['invoice_number']} | {inv['invoice_date']} | "
                        f"{inv['customer_name']:<25} | ${inv['total_amount']:>10.2f}\n"
                    )
                output += "\n"

        return output
