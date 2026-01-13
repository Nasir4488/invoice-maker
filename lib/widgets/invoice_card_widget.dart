import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invoice_maker/utils/invoice_currency_formatter.dart';

class InvoiceCardWidget extends StatelessWidget {
  final Map<String, dynamic> invoice;
  final VoidCallback? onTap;
  final Function(String, Map<String, dynamic>)? onAction;

  const InvoiceCardWidget({
    super.key,
    required this.invoice,
    this.onTap,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap ?? () {
          if (onAction != null) {
            onAction!('view', invoice);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF667EEA).withOpacity(0.1),
                  child: Text(
                    _getClientInitials((invoice['clientName'] ?? invoice['client'] ?? 'Unknown').toString()),
                    style: const TextStyle(
                      color: Color(0xFF667EEA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (invoice['invoiceNumber'] ?? invoice['id'] ?? 'N/A').toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (invoice['clientName'] ?? invoice['client'] ?? 'Unknown Client').toString(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: _buildStatusChip((invoice['status'] ?? 'draft').toString()),
                ),
                if (onAction != null)
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    iconSize: 20,
                    onSelected: (value) => onAction!(value, invoice),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: "view", child: Text("View")),
                      const PopupMenuItem(value: "change_status", child: Text("Change Status")),
                      const PopupMenuItem(value: "edit", child: Text("Edit")),
                      const PopupMenuItem(value: "duplicate", child: Text("Duplicate")),
                      const PopupMenuItem(value: "send", child: Text("Send")),
                      const PopupMenuItem(value: "download", child: Text("Download")),
                      const PopupMenuItem(value: "delete", child: Text("Delete")),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Amount",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        _formatCurrency((invoice['total'] ?? invoice['amount'] ?? 0).toDouble(), invoice),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Due Date",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        _formatDate(invoice['dueDate']),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _isOverdue(invoice['dueDate']) ? Colors.red : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Items",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        "${_getItemsCount(invoice['items'])}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final statusLabel = _getStatusLabel(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return 'Draft';
      case 'sent':
        return 'Sent';
      case 'pending':
        return 'Pending';
      case 'paid':
        return 'Paid';
      case 'overdue':
        return 'Overdue';
      default:
        return status;
    }
  }

  String _formatCurrency(double amount, Map<String, dynamic> invoice) {
    final invoiceCurrency = invoice['currency'] as String?;
    return formatInvoiceCurrency(amount, invoiceCurrency);
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      DateTime dateTime;
      if (date is Timestamp) {
        dateTime = date.toDate();
      } else if (date is String) {
        if (date.contains('/')) {
          final parts = date.split('/');
          if (parts.length == 3) {
            dateTime = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          } else {
            return date;
          }
        } else {
          dateTime = DateTime.parse(date);
        }
      } else {
        return 'N/A';
      }
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[dateTime.month - 1]} ${dateTime.day.toString().padLeft(2, '0')}, ${dateTime.year}';
    } catch (e) {
      return date.toString();
    }
  }

  String _getClientInitials(String clientName) {
    if (clientName.isEmpty) return '?';
    final words = clientName.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return clientName[0].toUpperCase();
  }

  int _getItemsCount(dynamic items) {
    if (items == null) return 0;
    if (items is List) return items.length;
    if (items is int) return items;
    return 0;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "paid":
        return Colors.green;
      case "sent":
        return Colors.blue;
      case "pending":
        return Colors.orange;
      case "overdue":
        return Colors.red;
      case "draft":
        return Colors.grey;
      default:
        return const Color(0xFF667EEA);
    }
  }

  bool _isOverdue(dynamic dueDate) {
    if (dueDate == null) return false;
    try {
      DateTime dateTime;
      if (dueDate is Timestamp) {
        dateTime = dueDate.toDate();
      } else if (dueDate is String) {
        if (dueDate.contains('/')) {
          final parts = dueDate.split('/');
          if (parts.length == 3) {
            dateTime = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          } else {
            return false;
          }
        } else {
          dateTime = DateTime.parse(dueDate);
        }
      } else {
        return false;
      }
      return dateTime.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }
}

