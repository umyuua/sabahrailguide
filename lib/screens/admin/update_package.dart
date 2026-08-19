import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../database/db_helper.dart';
import '../../models/package.dart';

class UpdatePackageScreen extends StatefulWidget {
  final Map<String, dynamic>? package;

  const UpdatePackageScreen({super.key, this.package});

  @override
  State<UpdatePackageScreen> createState() => _UpdatePackageScreenState();
}

class _UpdatePackageScreenState extends State<UpdatePackageScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _feeController;

  Uint8List? _imageBytes;
  bool _isLoading = false;

  bool get isEditMode => widget.package != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.package?['packagename'] ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.package?['details'] ?? '',
    );
    _feeController = TextEditingController(
      text: widget.package?['fee']?.toString() ?? '',
    );

    // Set existing image in edit mode
    _imageBytes = widget.package?['image'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  // ===== IMAGE PICKER =====
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  // ===== SAVE PACKAGE =====
  Future<void> _savePackage() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageBytes == null) {
      _showSnackBar('Please select an image', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    final package = Package(
      id: widget.package?['id'],
      packagename: _nameController.text.trim(),
      details: _descriptionController.text.trim(),
      fee: double.tryParse(_feeController.text.trim()) ?? 0,
      image: _imageBytes!,
    );

    try {
      if (isEditMode) {
        await DBHelper.updatePackage(package);
        _showSnackBar('Package updated successfully!', Colors.green);
      } else {
        await DBHelper.insertPackage(package);
        _showSnackBar('Package added successfully!', Colors.green);
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ===== DELETE PACKAGE =====
  Future<void> _deletePackage() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Package'),
        content: const Text(
          'Are you sure you want to delete this package? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await DBHelper.deletePackage(widget.package!['id']);
      _showSnackBar('Package deleted successfully!', Colors.orange);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showSnackBar('Error deleting: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Update Package' : 'Add New Package'),
        actions: [
          if (isEditMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _isLoading ? null : _deletePackage,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== IMAGE PICKER =====
              InkWell(
                onTap: _isLoading ? null : _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey),
                    color: Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _imageBytes != null
                        ? Image.memory(
                            _imageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.image, size: 40, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Tap to select image'),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _buildTextField(
                _nameController,
                'Package Name',
                Icons.train,
                'Please enter package name',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _descriptionController,
                'Details',
                Icons.description,
                'Please enter package details',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _feeController,
                'Fee',
                Icons.payments,
                'Please enter fee',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _savePackage,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(isEditMode ? Icons.save : Icons.add),
                  label: Text(
                    _isLoading
                        ? 'Saving...'
                        : (isEditMode ? 'Update Package' : 'Add Package'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    String? validatorMessage, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        alignLabelWithHint: maxLines > 1,
      ),
      validator: validatorMessage != null
          ? (value) => value == null || value.isEmpty ? validatorMessage : null
          : null,
    );
  }
}
