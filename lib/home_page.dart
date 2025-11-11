import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  final int bid;
  final String bname;

  const HomePage({super.key, required this.bid, required this.bname});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> customers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCustomers();
  }

  // ---------------------------
  // Fetch customers by branch ID
  // ---------------------------
  Future<void> fetchCustomers() async {
    setState(() => isLoading = true);

    final url =
        'https://aarohidevelopers.com/dalmil/api/customers/branch/${widget.bid}?t=${DateTime.now().millisecondsSinceEpoch}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Cache-Control": "no-cache, no-store, must-revalidate",
          "Pragma": "no-cache",
          "Connection": "close",
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          customers = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        showMessage('Failed to load customers: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      showMessage('Error: $e');
      setState(() => isLoading = false);
    }
  }

  // ---------------------------
  // Add new customer
  // ---------------------------
  Future<void> addCustomer(String cname, String? mobile) async {
    final url = Uri.parse('https://aarohidevelopers.com/dalmil/api/customers');
    final payload = {
      "cname": cname,
      "mobile": mobile ?? "",
      "branch": {"bid": widget.bid}
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context);
        showMessage('Customer added successfully');
        Future.delayed(const Duration(milliseconds: 300), fetchCustomers);
      } else {
        showMessage('Failed to add customer: ${response.statusCode}');
      }
    } catch (e) {
      showMessage('Error: $e');
    }
  }

  // ---------------------------
  // Update customer
  // ---------------------------
  Future<void> updateCustomer(int id, String cname, String? mobile) async {
    final url =
    Uri.parse('https://aarohidevelopers.com/dalmil/api/customers/$id');
    final payload = {
      "cid": id,
      "cname": cname,
      "mobile": mobile ?? "",
      "branch": {"bid": widget.bid}
    };

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context);
        showMessage('Customer updated');
        fetchCustomers();
      } else {
        showMessage('Update failed: ${response.statusCode}');
      }
    } catch (e) {
      showMessage('Error: $e');
    }
  }

  // ---------------------------
  // Delete customer
  // ---------------------------
  Future<void> deleteCustomer(int id) async {
    final url =
    Uri.parse('https://aarohidevelopers.com/dalmil/api/customers/$id');
    try {
      final response = await http.delete(url);
      if (response.statusCode == 200) {
        showMessage('Customer deleted');
        fetchCustomers();
      } else {
        showMessage('Delete failed: ${response.statusCode}');
      }
    } catch (e) {
      showMessage('Error: $e');
    }
  }

  // ---------------------------
  // Snackbar message
  // ---------------------------
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------
  // Add/Edit dialog
  // ---------------------------
  void showCustomerDialog({Map<String, dynamic>? existing}) {
    final cnameController =
    TextEditingController(text: existing?['cname'] ?? '');
    final mobileController =
    TextEditingController(text: existing?['mobile'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add Customer' : 'Edit Customer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cnameController,
              decoration: const InputDecoration(labelText: 'Customer Name'),
            ),
            TextField(
              controller: mobileController,
              decoration: const InputDecoration(labelText: 'Mobile (optional)'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final cname = cnameController.text.trim();
              final mobile = mobileController.text.trim();
              if (cname.isEmpty) {
                showMessage('Please enter a name');
                return;
              }
              if (existing == null) {
                addCustomer(cname, mobile.isEmpty ? null : mobile);
              } else {
                updateCustomer(existing['id'], cname, mobile.isEmpty ? null : mobile);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------------------
  // UI
  // ---------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home - ${widget.bname}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchCustomers,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : customers.isEmpty
          ? const Center(child: Text('No customers found'))
          : ListView.builder(
        itemCount: customers.length,
        itemBuilder: (context, index) {
          final c = customers[index];
          return Card(
            margin: const EdgeInsets.symmetric(
                vertical: 6.0, horizontal: 10.0),
            child: ExpansionTile(
              leading:
              const Icon(Icons.person, color: Colors.deepPurple),
              title: Text(c['cname'] ?? 'Unknown'),
              subtitle: Text(
                'Mobile: ${c['mobile']?.isNotEmpty == true ? c['mobile'] : 'N/A'}',
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_box_outlined),
                        label: const Text('Add Parcel'),
                        onPressed: () {
                          showMessage(
                              'Feature: Add parcel for ${c['cname']}');
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () =>
                                showCustomerDialog(existing: c),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () =>
                                deleteCustomer(c['id']),
                            icon: const Icon(Icons.delete),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent),
                            label: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCustomerDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
