import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/providers/customer_provider.dart';
import 'package:ps_rental/screens/customer_detail_screen.dart';
import 'package:ps_rental/screens/customer_form_screen.dart';
import 'package:ps_rental/models/customer.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({Key? key}) : super(key: key);

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  late TextEditingController _searchController;
  String _membershipFilter = 'semua'; // semua, bronze, silver, gold

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    
    // Load customers on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().fetchAllCustomers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    context.read<CustomerProvider>().fetchAllCustomers(
      search: value.isEmpty ? null : value,
      membership: _membershipFilter == 'semua' ? null : _membershipFilter,
    );
  }

  void _handleMembershipFilter(String? value) {
    if (value != null) {
      setState(() {
        _membershipFilter = value;
      });
      context.read<CustomerProvider>().fetchAllCustomers(
        search: _searchController.text.isEmpty ? null : _searchController.text,
        membership: value == 'semua' ? null : value,
      );
    }
  }

  Color _getMembershipColor(String level) {
    switch (level) {
      case 'gold':
        return Colors.amber;
      case 'silver':
        return Colors.grey[400] ?? Colors.grey;
      case 'bronze':
        return Colors.brown[400] ?? Colors.brown;
      default:
        return Colors.grey;
    }
  }

  String _getMembershipBadge(String level) {
    switch (level) {
      case 'gold':
        return '⭐ Gold';
      case 'silver':
        return '✨ Silver';
      case 'bronze':
        return '🥉 Bronze';
      default:
        return 'Bronze';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Pelanggan'),
        centerTitle: true,
        backgroundColor: Colors.purple,
        elevation: 0,
      ),
      body: Consumer<CustomerProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Search and Filter Section
              Container(
                color: Colors.purple[50],
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search TextField
                    TextField(
                      controller: _searchController,
                      onChanged: _handleSearch,
                      decoration: InputDecoration(
                        hintText: 'Cari pelanggan (nama / no HP / email)',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Membership Filter
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _membershipFilter,
                      items: [
                        DropdownMenuItem(
                          value: 'semua',
                          child: Text('📊 Semua Member (${provider.totalCustomers})'),
                        ),
                        DropdownMenuItem(
                          value: 'gold',
                          child: Text('⭐ Gold'),
                        ),
                        DropdownMenuItem(
                          value: 'silver',
                          child: Text('✨ Silver'),
                        ),
                        DropdownMenuItem(
                          value: 'bronze',
                          child: Text('🥉 Bronze'),
                        ),
                      ],
                      onChanged: _handleMembershipFilter,
                    ),
                  ],
                ),
              ),
              // Customer List
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.error != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Colors.red[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Terjadi Kesalahan',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(provider.error ?? ''),
                              ],
                            ),
                          )
                        : provider.customers.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.people_outline,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Belum ada pelanggan',
                                      style:
                                          Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tambahkan pelanggan baru untuk memulai',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: provider.customers.length,
                                itemBuilder: (context, index) {
                                  final customer = provider.customers[index];
                                  return _buildCustomerCard(context, customer);
                                },
                              ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CustomerFormScreen(),
            ),
          ).then((_) {
            // Refresh list setelah tambah customer
            context.read<CustomerProvider>().fetchAllCustomers();
          });
        },
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, Customer customer) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CustomerDetailScreen(customerId: customer.id),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: Colors.purple[200],
          child: Text(
            customer.name[0].toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        title: Text(
          customer.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (customer.phone != null)
              Text(
                '📞 ${customer.phone}',
                style: const TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 4),
            Text(
              'Total Rental: ${customer.totalRental} kali | Total Spent: Rp${customer.totalSpent.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getMembershipColor(customer.membershipLevel),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _getMembershipBadge(customer.membershipLevel),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
