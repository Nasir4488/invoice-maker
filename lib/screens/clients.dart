import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:invoice_maker/controllers/firebase_data_controller.dart';
import 'package:invoice_maker/screens/settings/CreateInvoiceScreen.dart';
import 'package:invoice_maker/utils/invoice_type.dart';
import 'package:invoice_maker/utils/invoice_currency_formatter.dart';
import 'package:invoice_maker/utils/currency_formatter.dart';

class Clients extends StatefulWidget {
  const Clients({super.key});

  @override
  State<Clients> createState() => _ClientsState();
}

class _ClientsState extends State<Clients> with TickerProviderStateMixin {
  final FirebaseDataController firebaseController = Get.find<FirebaseDataController>();
  late TabController _tabController;
  String _selectedFilter = "All";
  String _searchQuery = "";
  String _sortBy = "Name";
  bool _isListView = true;

  final List<String> _filterOptions = ["All", "Active", "Inactive", "VIP", "New"];
  final List<String> _sortOptions = ["Name", "Company", "Last Invoice", "Total Amount"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filterOptions.length, vsync: this);
    // Load clients from Firebase
    firebaseController.loadClients();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
    final filteredClients = _getFilteredClients();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
        body: firebaseController.isLoading.value
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF667EEA)))
          : Column(
        children: [
          // Summary Cards
          _buildSummaryCards(),

          // Filter Tabs
          _buildFilterTabs(),

          // Search and Sort Bar
          _buildSearchSortBar(),

          // Client List
          Expanded(
            child: filteredClients.isEmpty
                ? _buildEmptyState()
                : _isListView
                ? _buildListView(filteredClients)
                : _buildGridView(filteredClients),
          ),
        ],




      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewClient,
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        icon: const Icon(Icons.person_add_outlined, size: 24),
        label: const Text(
          "Add Client",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
    });
  }


  PreferredSizeWidget _buildAppBar() {

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,

      // leading: IconButton(
      //   icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
      //   onPressed: () => Navigator.pop(context),
      // ),
      title: const Text(
        "Clients",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isListView ? Icons.grid_view_outlined : Icons.list_outlined,
            color: const Color(0xFF667EEA),
          ),
          onPressed: () {
            setState(() => _isListView = !_isListView);
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.black87),
          onSelected: _handleMenuSelection,
          itemBuilder: (context) => [
            const PopupMenuItem(value: "export", child: Text("Export Clients")),
            const PopupMenuItem(value: "import", child: Text("Import Clients")),
            const PopupMenuItem(value: "groups", child: Text("Client Groups")),
            const PopupMenuItem(value: "merge", child: Text("Merge Duplicates")),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final stats = _calculateStats();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: "Total Clients",
              value: "${stats['totalClients']}",
              icon: Icons.people_outlined,
              color: const Color(0xFF667EEA),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: "Active",
              value: "${stats['activeClients']}",
              icon: Icons.trending_up_outlined,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: "VIP Clients",
              value: "${stats['vipClients']}",
              icon: Icons.star_outlined,
              color: Colors.amber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: const Color(0xFF667EEA),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF667EEA),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        tabs: _filterOptions.map((filter) {
          final count = _getFilterCount(filter);
          return Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filter),
                if (count > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: filter == "All"
                          ? const Color(0xFF667EEA)
                          : _getTypeColor(filter).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: filter == "All" ? Colors.white : _getTypeColor(filter),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
        onTap: (index) {
          setState(() => _selectedFilter = _filterOptions[index]);
        },
      ),
    );
  }

  Widget _buildSearchSortBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: "Search clients...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF667EEA)),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              value: _sortBy,
              underline: const SizedBox(),
              icon: const Icon(Icons.sort, color: Color(0xFF667EEA)),
              items: _sortOptions.map((String option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() => _sortBy = newValue);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> clients) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: clients.length,
      itemBuilder: (context, index) {
        final client = clients[index];
        return _buildClientCard(client);
      },
    );
  }

  Widget _buildGridView(List<Map<String, dynamic>> clients) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: clients.length,
      itemBuilder: (context, index) {
        final client = clients[index];
        return _buildClientGridCard(client);
      },
    );
  }

  Widget _buildClientCard(Map<String, dynamic> client) {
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
        onTap: () => _viewClientDetails(client),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _getAvatarColor(client["avatar"]),
                  child: Text(
                    client["avatar"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              client["name"],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          if (client["type"] == "VIP")
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        client["company"],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(client["status"]),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleClientAction(value, client),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: "view", child: Text("View Details")),
                    const PopupMenuItem(value: "edit", child: Text("Edit Client")),
                    const PopupMenuItem(value: "invoice", child: Text("Create Invoice")),
                    const PopupMenuItem(value: "call", child: Text("Call Client")),
                    const PopupMenuItem(value: "email", child: Text("Send Email")),
                    const PopupMenuItem(value: "delete", child: Text("Delete Client")),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.email_outlined, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    client["email"],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone_outlined, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  client["phone"],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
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
                        "Total Invoices",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        "${client["totalInvoices"]}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Amount",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        formatCurrency(client["totalAmount"]?.toDouble() ?? 0.0),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Last Invoice",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      client["lastInvoice"],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientGridCard(Map<String, dynamic> client) {
    return Container(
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
        onTap: () => _viewClientDetails(client),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: _getAvatarColor(client["avatar"]),
                  child: Text(
                    client["avatar"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Spacer(),
                if (client["type"] == "VIP")
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 16,
                  ),
                const SizedBox(width: 4),
                _buildStatusChip(client["status"]),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              client["name"],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              client["company"],
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              formatCurrency(client["totalAmount"]?.toDouble() ?? 0.0),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "${client["totalInvoices"]} invoices",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "No clients found",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Add your first client to get started",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addNewClient,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.person_add, color: Colors.white),
            label: const Text(
              "Add Client",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredClients() {
    final allClients = firebaseController.clients;
    final allInvoices = firebaseController.invoices;
    
    // Extract unique clients from invoices
    final Map<String, Map<String, dynamic>> clientsFromInvoices = {};
    
    for (var invoice in allInvoices) {
      final clientName = (invoice['clientName'] ?? invoice['client'] ?? '').toString().trim();
      final clientEmail = (invoice['clientEmail'] ?? '').toString().trim();
      
      if (clientName.isEmpty) continue;
      
      // Use email as key if available, otherwise use name
      final key = clientEmail.isNotEmpty 
          ? clientEmail.toLowerCase() 
          : clientName.toLowerCase();
      
      // If client doesn't exist or this invoice is newer, update the client info
      if (!clientsFromInvoices.containsKey(key)) {
        clientsFromInvoices[key] = {
          'name': clientName,
          'email': clientEmail,
          'address': invoice['clientAddress'] ?? '',
          'phone': '',
          'company': '',
          'status': 'Active',
          'type': 'Regular',
          'id': 'invoice_$key', // Temporary ID for invoice-based clients
          'fromInvoice': true, // Flag to identify invoice-based clients
        };
      }
    }
    
    // Combine clients from collection and invoices
    final Map<String, Map<String, dynamic>> combinedClients = {};
    
    // Add clients from Firebase collection
    for (var client in allClients) {
      final clientName = (client['name'] ?? client['clientName'] ?? '').toString().trim();
      final clientEmail = (client['email'] ?? client['clientEmail'] ?? '').toString().trim();
      
      if (clientName.isEmpty) continue;
      
      final key = clientEmail.isNotEmpty 
          ? clientEmail.toLowerCase() 
          : clientName.toLowerCase();
      
      combinedClients[key] = {
        ...client,
        'name': clientName,
        'email': clientEmail,
        'fromInvoice': false,
      };
    }
    
    // Add clients from invoices (only if not already in collection)
    for (var entry in clientsFromInvoices.entries) {
      if (!combinedClients.containsKey(entry.key)) {
        combinedClients[entry.key] = entry.value;
      }
    }
    
    // Convert to list and enrich with invoice statistics
    final enrichedClients = combinedClients.values.map((client) {
      final clientName = (client['name'] ?? client['clientName'] ?? '').toString().trim();
      final clientEmail = (client['email'] ?? client['clientEmail'] ?? '').toString().trim();
      
      // Find invoices for this client (match by name or email)
      final clientInvoices = allInvoices.where((invoice) {
        final invoiceClientName = (invoice['clientName'] ?? invoice['client'] ?? '').toString().trim();
        final invoiceClientEmail = (invoice['clientEmail'] ?? '').toString().trim();
        
        // Match by email if both have emails
        if (clientEmail.isNotEmpty && invoiceClientEmail.isNotEmpty) {
          return clientEmail.toLowerCase() == invoiceClientEmail.toLowerCase();
        }
        // Otherwise match by name
        if (clientName.isNotEmpty && invoiceClientName.isNotEmpty) {
          return clientName.toLowerCase() == invoiceClientName.toLowerCase();
        }
        return false;
      }).toList();
      
      // Calculate statistics
      double totalAmount = 0;
      DateTime? lastInvoiceDate;
      
      for (var invoice in clientInvoices) {
        final amount = (invoice['total'] ?? invoice['amount'] ?? 0).toDouble();
        totalAmount += amount;
        
        // Get last invoice date
        try {
          DateTime? invoiceDate;
          if (invoice['createdAt'] != null) {
            if (invoice['createdAt'] is Timestamp) {
              invoiceDate = (invoice['createdAt'] as Timestamp).toDate();
            } else if (invoice['createdAt'] is String) {
              invoiceDate = DateTime.parse(invoice['createdAt']);
            }
          }
          if (invoiceDate != null && (lastInvoiceDate == null || invoiceDate.isAfter(lastInvoiceDate))) {
            lastInvoiceDate = invoiceDate;
          }
        } catch (e) {
          // Ignore date parsing errors
        }
      }
      
      return {
        ...client,
        'name': clientName.isEmpty ? (client['company'] ?? 'Unknown') : clientName,
        'company': client['company'] ?? '',
        'email': clientEmail.isEmpty ? (client['email'] ?? '') : clientEmail,
        'phone': client['phone'] ?? '',
        'address': client['address'] ?? client['clientAddress'] ?? '',
        'status': client['status'] ?? 'Active',
        'type': client['type'] ?? (totalAmount > 50000 ? 'VIP' : 'Regular'),
        'totalInvoices': clientInvoices.length,
        'totalAmount': totalAmount,
        'lastInvoice': lastInvoiceDate != null 
            ? "${lastInvoiceDate.day}/${lastInvoiceDate.month}/${lastInvoiceDate.year}"
            : 'N/A',
        'avatar': _getClientInitials(clientName.isEmpty ? (client['company'] ?? 'Unknown') : clientName),
      };
    }).toList();
    
    var filtered = enrichedClients.where((client) {
      // Filter by status/type
      final status = (client["status"] ?? 'Active').toString();
      final type = (client["type"] ?? 'Regular').toString();
      bool statusMatch = _selectedFilter == "All" ||
          status == _selectedFilter ||
          type == _selectedFilter;

      // Filter by search query
      final name = (client["name"] ?? '').toString();
      final company = (client["company"] ?? '').toString();
      final email = (client["email"] ?? '').toString();
      bool searchMatch = _searchQuery.isEmpty ||
          name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          company.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          email.toLowerCase().contains(_searchQuery.toLowerCase());

      return statusMatch && searchMatch;
    }).toList();

    // Sort clients
    filtered.sort((a, b) {
      switch (_sortBy) {
        case "Company":
          final companyA = (a["company"] ?? '').toString();
          final companyB = (b["company"] ?? '').toString();
          return companyA.compareTo(companyB);
        case "Last Invoice":
          final dateA = _parseDate(a["lastInvoice"]);
          final dateB = _parseDate(b["lastInvoice"]);
          return dateB.compareTo(dateA);
        case "Total Amount":
          final amountA = (a["totalAmount"] ?? 0).toDouble();
          final amountB = (b["totalAmount"] ?? 0).toDouble();
          return amountB.compareTo(amountA);
        case "Name":
        default:
          final nameA = (a["name"] ?? '').toString();
          final nameB = (b["name"] ?? '').toString();
          return nameA.compareTo(nameB);
      }
    });

    return filtered;
  }
  
  String _getClientInitials(String name) {
    if (name.isEmpty) return '?';
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
  
  DateTime _parseDate(dynamic date) {
    if (date == null || date == 'N/A') return DateTime(1970);
    try {
      if (date is String && date.contains('/')) {
        final parts = date.split('/');
        if (parts.length == 3) {
          return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        }
      }
      return DateTime.parse(date.toString());
    } catch (e) {
      return DateTime(1970);
    }
  }

  Map<String, int> _calculateStats() {
    final allClients = firebaseController.clients;
    int totalClients = allClients.length;
    int activeClients = allClients.where((client) => 
      (client["status"] ?? 'Active').toString() == "Active").length;
    int vipClients = allClients.where((client) => 
      (client["type"] ?? '').toString() == "VIP").length;

    return {
      "totalClients": totalClients,
      "activeClients": activeClients,
      "vipClients": vipClients,
    };
  }

  int _getFilterCount(String filter) {
    final allClients = firebaseController.clients;
    if (filter == "All") return allClients.length;
    return allClients.where((client) =>
      (client["status"] ?? '').toString() == filter || 
      (client["type"] ?? '').toString() == filter).length;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Active":
        return Colors.green;
      case "Inactive":
        return Colors.red;
      default:
        return const Color(0xFF667EEA);
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case "VIP":
        return Colors.amber;
      case "New":
        return Colors.blue;
      case "Active":
        return Colors.green;
      case "Inactive":
        return Colors.red;
      default:
        return const Color(0xFF667EEA);
    }
  }

  Color _getAvatarColor(String avatar) {
    final colors = [
      const Color(0xFF667EEA),
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.cyan,
    ];
    return colors[avatar.hashCode % colors.length];
  }

  void _addNewClient() {
    _showAddEditClientDialog();
  }

  void _viewClientDetails(Map<String, dynamic> client) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ClientDetailsScreen(client: client),
      ),
    );
  }

  void _editClient(Map<String, dynamic> client) {
    _showAddEditClientDialog(client: client);
  }

  void _createInvoiceForClient(Map<String, dynamic> client) {
    final clientName = (client['name'] ?? '').toString();
    final clientEmail = (client['email'] ?? '').toString();
    final clientAddress = (client['address'] ?? '').toString();
    
    if (clientName.isEmpty) {
      _showSnackBar("Client name is required to create invoice");
      return;
    }

    // Navigate to create invoice screen with pre-filled client data
    Get.to(() => CreateInvoiceScreen(
      invoiceType: InvoiceType.business,
      initialClientData: {
        'clientName': clientName,
        'clientEmail': clientEmail,
        'clientAddress': clientAddress,
      },
    ));
  }

  Future<void> _callClient(Map<String, dynamic> client) async {
    final phone = (client['phone'] ?? '').toString().trim();
    if (phone.isEmpty) {
      _showSnackBar("Phone number not available");
      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showSnackBar("Cannot make phone call");
      }
    } catch (e) {
      _showSnackBar("Error: ${e.toString()}");
    }
  }

  Future<void> _emailClient(Map<String, dynamic> client) async {
    final email = (client['email'] ?? '').toString().trim();
    if (email.isEmpty) {
      _showSnackBar("Email address not available");
      return;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Invoice Inquiry',
        'body': 'Hello ${client['name']},\n\n',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        _showSnackBar("Cannot open email client");
      }
    } catch (e) {
      _showSnackBar("Error: ${e.toString()}");
    }
  }

  void _handleClientAction(String action, Map<String, dynamic> client) {
    switch (action) {
      case "view":
        _viewClientDetails(client);
        break;
      case "edit":
        _editClient(client);
        break;
      case "invoice":
        _createInvoiceForClient(client);
        break;
      case "call":
        _callClient(client);
        break;
      case "email":
        _emailClient(client);
        break;
      case "delete":
        _showDeleteConfirmation(client);
        break;
    }
  }

  void _showAddEditClientDialog({Map<String, dynamic>? client}) {
    final isEditing = client != null;
    final nameController = TextEditingController(text: client?['name'] ?? '');
    final emailController = TextEditingController(text: client?['email'] ?? '');
    final phoneController = TextEditingController(text: client?['phone'] ?? '');
    final addressController = TextEditingController(text: client?['address'] ?? '');
    final companyController = TextEditingController(text: client?['company'] ?? '');
    
    String selectedStatus = client?['status'] ?? 'Active';
    String selectedType = client?['type'] ?? 'Regular';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isEditing ? "Edit Client" : "Add New Client"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Name *",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: "Phone",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: companyController,
                  decoration: const InputDecoration(
                    labelText: "Company",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: "Address",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: "Status",
                    border: OutlineInputBorder(),
                  ),
                  items: ['Active', 'Inactive'].map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedStatus = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: "Type",
                    border: OutlineInputBorder(),
                  ),
                  items: ['Regular', 'VIP', 'New'].map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedType = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) {
                  _showSnackBar("Name is required");
                  return;
                }

                final clientData = {
                  'name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'phone': phoneController.text.trim(),
                  'address': addressController.text.trim(),
                  'company': companyController.text.trim(),
                  'status': selectedStatus,
                  'type': selectedType,
                };

                if (isEditing && client['id'] != null) {
                  clientData['id'] = client['id'];
                }

                final success = await firebaseController.saveClient(clientData);
                Navigator.pop(context);
                
                if (success) {
                  _showSnackBar(isEditing ? "Client updated successfully" : "Client added successfully");
                } else {
                  _showSnackBar("Failed to save client");
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: Text(
                isEditing ? "Update" : "Add",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuSelection(String selection) {
    switch (selection) {
      case "export":
        _showSnackBar("Export client data");
        break;
      case "import":
        _showSnackBar("Import client data");
        break;
      case "groups":
        _showSnackBar("Manage client groups");
        break;
      case "merge":
        _showSnackBar("Merge duplicate clients");
        break;
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Client"),
        content: Text("Are you sure you want to delete ${client['name']}? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final clientId = client['id'];
              if (clientId != null) {
                final success = await firebaseController.deleteClient(clientId);
                if (success) {
                  _showSnackBar("Client deleted successfully");
                } else {
                  _showSnackBar("Failed to delete client");
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF667EEA),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// Client Details Screen
class _ClientDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> client;
  final FirebaseDataController firebaseController = Get.find<FirebaseDataController>();

  _ClientDetailsScreen({required this.client});

  @override
  Widget build(BuildContext context) {
    final allInvoices = firebaseController.invoices;
    final clientName = (client['name'] ?? '').toString();
    final clientEmail = (client['email'] ?? '').toString();
    
    // Get all invoices for this client
    final clientInvoices = allInvoices.where((invoice) {
      final invoiceClientName = (invoice['clientName'] ?? invoice['client'] ?? '').toString().trim();
      final invoiceClientEmail = (invoice['clientEmail'] ?? '').toString().trim();
      
      if (clientEmail.isNotEmpty && invoiceClientEmail.isNotEmpty) {
        return clientEmail.toLowerCase() == invoiceClientEmail.toLowerCase();
      }
      return clientName.toLowerCase() == invoiceClientName.toLowerCase();
    }).toList();

    // Calculate statistics
    double totalAmount = 0;
    DateTime? lastInvoiceDate;
    int paidInvoices = 0;
    int pendingInvoices = 0;

    for (var invoice in clientInvoices) {
      final amount = (invoice['total'] ?? invoice['amount'] ?? 0).toDouble();
      totalAmount += amount;
      
      final status = (invoice['status'] ?? 'draft').toString().toLowerCase();
      if (status == 'paid') paidInvoices++;
      if (status == 'pending' || status == 'sent') pendingInvoices++;
      
      try {
        DateTime? invoiceDate;
        if (invoice['createdAt'] != null) {
          if (invoice['createdAt'] is Timestamp) {
            invoiceDate = (invoice['createdAt'] as Timestamp).toDate();
          }
        }
        if (invoiceDate != null && (lastInvoiceDate == null || invoiceDate.isAfter(lastInvoiceDate))) {
          lastInvoiceDate = invoiceDate;
        }
      } catch (e) {
        // Ignore
      }
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Client Details",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF667EEA)),
            onPressed: () {
              Navigator.pop(context);
              // Trigger edit from parent
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Client Info Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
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
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: _getAvatarColor(clientName),
                    child: Text(
                      _getClientInitials(clientName),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    clientName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  if (client['company'] != null && client['company'].toString().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      client['company'].toString(),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (client['email'] != null && client['email'].toString().isNotEmpty)
                        _buildActionButton(
                          icon: Icons.email_outlined,
                          label: "Email",
                          onTap: () => _emailClient(context, client),
                        ),
                      if (client['phone'] != null && client['phone'].toString().isNotEmpty) ...[
                        const SizedBox(width: 16),
                        _buildActionButton(
                          icon: Icons.phone_outlined,
                          label: "Call",
                          onTap: () => _callClient(context, client),
                        ),
                      ],
                      const SizedBox(width: 16),
                      _buildActionButton(
                        icon: Icons.receipt_long_outlined,
                        label: "Invoice",
                        onTap: () => _createInvoice(context, client),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Statistics Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "Total Invoices",
                      value: "${clientInvoices.length}",
                      icon: Icons.receipt_long,
                      color: const Color(0xFF667EEA),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: "Total Amount",
                      value: formatCurrency(totalAmount),
                      icon: Icons.attach_money,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "Paid",
                      value: "$paidInvoices",
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: "Pending",
                      value: "$pendingInvoices",
                      icon: Icons.pending,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),

            // Contact Information
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Contact Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (client['email'] != null && client['email'].toString().isNotEmpty)
                    _buildInfoRow(Icons.email_outlined, "Email", client['email'].toString()),
                  if (client['phone'] != null && client['phone'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.phone_outlined, "Phone", client['phone'].toString()),
                  ],
                  if (client['address'] != null && client['address'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.location_on_outlined, "Address", client['address'].toString()),
                  ],
                ],
              ),
            ),

            // Recent Invoices
            if (clientInvoices.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recent Invoices",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...clientInvoices.take(5).map((invoice) => _buildInvoiceListItem(invoice)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF667EEA).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF667EEA), size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF667EEA),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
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
    );
  }

  Widget _buildInvoiceListItem(Map<String, dynamic> invoice) {
    final invoiceNumber = (invoice['invoiceNumber'] ?? invoice['id'] ?? 'N/A').toString();
    final amount = (invoice['total'] ?? invoice['amount'] ?? 0).toDouble();
    final status = (invoice['status'] ?? 'draft').toString();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoiceNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatInvoiceCurrency(amount, invoice['currency'] as String?),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
      case 'sent':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF667EEA),
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];
    return colors[name.hashCode % colors.length];
  }

  String _getClientInitials(String name) {
    if (name.isEmpty) return '?';
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Future<void> _callClient(BuildContext context, Map<String, dynamic> client) async {
    final phone = (client['phone'] ?? '').toString().trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone number not available")),
      );
      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  Future<void> _emailClient(BuildContext context, Map<String, dynamic> client) async {
    final email = (client['email'] ?? '').toString().trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email address not available")),
      );
      return;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Invoice Inquiry',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  void _createInvoice(BuildContext context, Map<String, dynamic> client) {
    final clientName = (client['name'] ?? '').toString();
    final clientEmail = (client['email'] ?? '').toString();
    final clientAddress = (client['address'] ?? '').toString();
    
    Navigator.pop(context);
    Get.to(() => CreateInvoiceScreen(
      invoiceType: InvoiceType.business,
      initialClientData: {
        'clientName': clientName,
        'clientEmail': clientEmail,
        'clientAddress': clientAddress,
      },
    ));
  }
}