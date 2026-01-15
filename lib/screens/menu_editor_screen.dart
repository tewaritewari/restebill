import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/menu_provider.dart';
import '../models/menu_item.dart';

class MenuEditorScreen extends StatefulWidget {
  const MenuEditorScreen({super.key});

  @override
  MenuEditorScreenState createState() => MenuEditorScreenState();
}

class MenuEditorScreenState extends State<MenuEditorScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MenuProvider>(context, listen: false).loadMenuItems();
    });
  }

  Future<void> _pickImage(MenuProvider menuProvider, {MenuItemModel? item}) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      if (item != null) {
        final updatedItem = MenuItemModel(
          id: item.id,
          name: item.name,
          price: item.price,
          gst: item.gst,
          image: image.path,
        );
        menuProvider.updateMenuItem(updatedItem);
      } else {
        _showAddItemDialog(menuProvider, imagePath: image.path);
      }
    }
  }

  void _showAddItemDialog(MenuProvider menuProvider, {MenuItemModel? item, String? imagePath}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final priceController = TextEditingController(text: item?.price.toString() ?? '');
    final gstController = TextEditingController(text: item != null ? (item.gst * 100).toString() : '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Add Menu Item' : 'Edit Menu Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: gstController,
                decoration: const InputDecoration(labelText: 'GST Rate (%)'),
                keyboardType: TextInputType.number,
              ),
              if (imagePath != null || (item?.image.isNotEmpty ?? false))
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Image.file(File(imagePath ?? item!.image), height: 100),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final updatedItem = MenuItemModel(
                  id: item?.id,
                  name: nameController.text,
                  price: double.parse(priceController.text),
                  gst: double.parse(gstController.text) / 100,
                  image: imagePath ?? item?.image ?? '',
                );
                if (item == null) {
                  menuProvider.addMenuItem(updatedItem);
                } else {
                  menuProvider.updateMenuItem(updatedItem);
                }
                Navigator.pop(context);
              },
              child: Text(item == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Editor'),
      ),
      body: ListView.builder(
        itemCount: menuProvider.menuItems.length,
        itemBuilder: (context, index) {
          final item = menuProvider.menuItems[index];
          return ListTile(
            leading: item.image.isNotEmpty
                ? Image.file(File(item.image), width: 50, height: 50, fit: BoxFit.cover)
                : const Icon(Icons.image_not_supported, size: 50),
            title: Text(item.name),
            subtitle: Text('₹${item.price.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showAddItemDialog(menuProvider, item: item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => menuProvider.deleteMenuItem(item.id!),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _pickImage(menuProvider),
        child: const Icon(Icons.add),
      ),
    );
  }
}
