// ============================================================================
// Module 18–19: Admin Panel Screen (Enhanced + Styled)
// ----------------------------------------------------------------------------
// Module 18 → Added collapsible sections for Add Product & Existing Products
// Module 19 → Improved UI consistency, branding colors, and layout polish
// ============================================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_order_screen.dart';
import 'package:ecommerce_app/screens/admin_chat_list_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = false;
  bool _showAddProduct = false;
  bool _showProductList = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _firestore.collection('products').add({
        'name': _nameController.text.trim(),
        'price': double.parse(_priceController.text),
        'imageUrl': _imageController.text.trim(),
        'description': _descriptionController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Product added successfully!'),
          backgroundColor: Theme.of(context).colorScheme.secondary,
        ),
      );

      _nameController.clear();
      _priceController.clear();
      _imageController.clear();
      _descriptionController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding product: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ Delete product
  Future<void> _deleteProduct(String id) async {
    try {
      await _firestore.collection('products').doc(id).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('🗑 Product deleted successfully'),
          backgroundColor: Theme.of(context).colorScheme.secondary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete product: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  // ✅ Styled Menu Button
  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: ElevatedButton.icon(
        icon: Icon(icon, color: colorScheme.primary),
        label: Text(
          label,
          style: TextStyle(fontSize: 16, color: colorScheme.primary),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          alignment: Alignment.centerLeft,
          elevation: 0,
        ),
        onPressed: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🟣 TOP SECTION – Admin Quick Actions
            _buildMenuButton(
              icon: Icons.list_alt,
              label: 'Manage Orders',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminOrderScreen()),
                );
              },
            ),
            _buildMenuButton(
              icon: Icons.chat,
              label: 'Admin–User Chats',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminChatListScreen()),
                );
              },
            ),

            const SizedBox(height: 25),
            const Divider(thickness: 1),
            const SizedBox(height: 10),

            // 🟣 ADD PRODUCT SECTION
            ExpansionTile(
              initiallyExpanded: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              collapsedBackgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
              title: Text(
                '➕ Add New Product',
                style: TextStyle(
                  fontSize: 18,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onExpansionChanged: (expanded) {
                setState(() => _showAddProduct = expanded);
              },
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Product Name'),
                          validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Price'),
                          validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _imageController,
                          decoration: const InputDecoration(labelText: 'Image URL'),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Description'),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_box_outlined),
                          label: _isLoading
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white),
                          )
                              : const Text('Add Product'),
                          onPressed: _isLoading ? null : _addProduct,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 🟣 EXISTING PRODUCTS SECTION
            ExpansionTile(
              initiallyExpanded: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              collapsedBackgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
              title: Text(
                '📦 Existing Products',
                style: TextStyle(
                  fontSize: 18,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onExpansionChanged: (expanded) {
                setState(() => _showProductList = expanded);
              },
              children: [
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('products')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                          child: CircularProgressIndicator(color: colorScheme.primary));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Text('No products available.'),
                      );
                    }

                    final products = snapshot.data!.docs;

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final doc = products[index];
                        final data = doc.data() as Map<String, dynamic>;

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: (data['imageUrl'] != null &&
                                (data['imageUrl'] as String).isNotEmpty)
                                ? Image.network(
                              data['imageUrl'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                                : const Icon(Icons.image_not_supported, size: 40),
                            title: Text(data['name'] ?? 'Unnamed Product'),
                            subtitle: Text(
                                '₱${(data['price'] ?? 0)} — ${data['description'] ?? ''}'),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: colorScheme.error),
                              onPressed: () => _deleteProduct(doc.id),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 25),
            const Divider(thickness: 1),

            // 🟣 FUTURE SETTINGS PLACEHOLDER
            _buildMenuButton(
              icon: Icons.settings,
              label: 'System Settings (Coming Soon)',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}