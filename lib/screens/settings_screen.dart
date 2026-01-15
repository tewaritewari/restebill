import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late SettingsService _settingsService;

  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _upiController;

  @override
  void initState() {
    super.initState();
    _settingsService = Provider.of<SettingsService>(context, listen: false);
    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _upiController = TextEditingController();
    _loadCafeDetails();
  }

  Future<void> _loadCafeDetails() async {
    await _settingsService.loadSettings();
    if (mounted) {
      setState(() {
        _nameController.text = _settingsService.settings['cafeName']!;
        _addressController.text = _settingsService.settings['cafeAddress']!;
        _upiController.text = _settingsService.settings['upiId']!;
      });
    }
  }

  Future<void> _saveCafeDetails() async {
    if (_formKey.currentState!.validate()) {
      await _settingsService.saveCafeDetails(
        name: _nameController.text,
        address: _addressController.text,
        upiId: _upiController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cafe details saved successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cafe Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Tewari Say Cheese',
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Cafe Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the cafe name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Cafe Address',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the cafe address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _upiController,
                decoration: const InputDecoration(
                  labelText: 'UPI ID',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the UPI ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveCafeDetails,
                child: const Text('Save Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
