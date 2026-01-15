import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../services/database_helper.dart';
import 'dart:developer' as developer;

class MenuProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<MenuItemModel> _menuItems = [];

  List<MenuItemModel> get menuItems => _menuItems;

  Future<void> loadMenuItems() async {
    developer.log('Loading menu items...', name: 'MenuProvider');
    try {
      _menuItems = await _dbHelper.getMenuItems();
      developer.log('Loaded ${_menuItems.length} menu items.', name: 'MenuProvider');
      notifyListeners();
    } catch (e, s) {
        developer.log(
        'Error loading menu items',
        name: 'my_app.menu',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> addMenuItem(MenuItemModel item) async {
    developer.log('Adding menu item: ${item.name}', name: 'MenuProvider');
    try {
      await _dbHelper.insertMenuItem(item);
      await loadMenuItems();
      developer.log('Menu item added successfully.', name: 'MenuProvider');
    } catch (e, s) {
        developer.log(
        'Error adding menu item',
        name: 'my_app.menu',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> updateMenuItem(MenuItemModel item) async {
    developer.log('Updating menu item: ${item.name}', name: 'MenuProvider');
    try {
      await _dbHelper.updateMenuItem(item);
      await loadMenuItems();
      developer.log('Menu item updated successfully.', name: 'MenuProvider');
    } catch (e, s) {
        developer.log(
        'Error updating menu item',
        name: 'my_app.menu',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> deleteMenuItem(int id) async {
    developer.log('Deleting menu item: $id', name: 'MenuProvider');
    try {
      await _dbHelper.deleteMenuItem(id);
      await loadMenuItems();
      developer.log('Menu item deleted successfully.', name: 'MenuProvider');
    } catch (e, s) {
        developer.log(
        'Error deleting menu item',
        name: 'my_app.menu',
        error: e,
        stackTrace: s,
      );
    }
  }
}
