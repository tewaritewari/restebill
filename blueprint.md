'''# Cafe POS Application Blueprint

## Overview

This document outlines the architecture and implementation of a Point-of-Sale (POS) application for a cafe, built with Flutter. The application is designed to be intuitive, efficient, and feature-rich, catering to the daily operational needs of a small to medium-sized cafe.

## Style, Design, and Features

### 1. Project Structure

The project is organized into the following directories:

- `lib`
  - `main.dart`: The main entry point of the application.
  - `models`: Contains the data models for the application (e.g., `category.dart`, `menu_item.dart`).
  - `providers`: Manages the application's state using the `provider` package (e.g., `menu_provider.dart`, `order_provider.dart`, `expense_provider.dart`).
  - `screens`: Contains the UI for each screen of the application (e.g., `home_screen.dart`, `order_details_screen.dart`, `sales_report_screen.dart`).
  - `services`: Encapsulates business logic and data persistence (e.g., `settings_service.dart`, `database_helper.dart`, `receipt_service.dart`, `sales_report_service.dart`).
  - `theme`: Defines the application's visual theme (e.g., `app_theme.dart`).
- `test`: Contains the application's tests.
- `pubspec.yaml`: Defines the project's dependencies and assets.

### 2. Core Features

- **Menu Management:**
  - Add, edit, and delete menu items.
  - Organize menu items into categories.
  - View the entire menu with a search functionality.

- **Order Management:**
  - Create new orders by selecting items from the menu.
  - View and manage the current order in a cart.
  - Increase or decrease the quantity of items in the cart.
  - A running total is displayed as items are added.

- **Payment Processing:**
  - Finalize orders and proceed to a payment screen.
  - Mark orders as paid.
  - Enter a customer name for the order.

- **Expense Tracking:**
  - Record daily expenses.
  - View a history of all recorded expenses.

- **Sales Reporting:**
  - View a sales report that calculates total sales, total expenses, and net profit.
  - Display a breakdown of sales by item.
  - Highlight the best-selling item.
  - Export the sales report as a PDF.

- **Order History and Receipts:**
  - View a history of all past orders.
  - View the details of a specific order.
  - Print a PDF receipt for an order.
  - Share a PDF receipt for an order.

- **Settings:**
  - Configure cafe details such as name, address, and UPI ID.

### 3. State Management

The application uses the `provider` package for state management. This allows for a clean separation of concerns between the UI and the application's data and business logic.

- `MenuProvider`: Manages the state of the menu, including loading, adding, updating, and deleting items.
- `OrderProvider`: Manages the state of the current order, including adding/removing items, increasing/decreasing item quantities, calculating the total, and placing the order. It also includes logic for calculating sales statistics.
- `ExpenseProvider`: Manages the state of expenses, including loading and adding new expenses.
- `ThemeProvider`: Manages the application's theme (light/dark mode).

### 4. Data Persistence

The application uses the `sqflite` package to store data locally in a SQLite database. The `database_helper.dart` service class encapsulates all database interactions, such as creating tables and performing CRUD operations for menu items, orders, and expenses.

### 5. User Interface

The UI is built using Flutter's Material Design widgets. The application features a clean and modern design with a consistent color scheme and typography.

- **Theme:** The application has a custom theme defined in `lib/theme/app_theme.dart`, with support for both light and dark modes.
- **Custom Fonts:** The `google_fonts` package is used to apply custom fonts throughout the application.
- **Responsive Design:** The UI is designed to be responsive and adapt to different screen sizes.

## Current Plan: Printing and Sharing

I have implemented a comprehensive receipt generation and sharing system.

### Changes Made:

1.  **Dependencies:**
    *   Added the `printing` package for PDF generation and printing.
    *   Added the `open_file` package to open shared PDF files.

2.  **Receipt Service:**
    *   Created `lib/services/receipt_service.dart` to handle the generation of PDF receipts for orders.

3.  **Order Details Screen:**
    *   Created `lib/screens/order_details_screen.dart` to display the details of a single order.
    *   Added "Print" and "Share" buttons to the order details screen.

4.  **Order History Screen:**
    *   Created `lib/screens/order_history_screen.dart` to display a list of all past orders.
    *   Tapping on an order now navigates to the `OrderDetailsScreen`.

5.  **Sales Report Export:**
    *   Created `lib/services/sales_report_service.dart` to handle the generation of PDF sales reports.
    *   Added an "Export Report" button to the `sales_report_screen.dart`.

### Result:

The application now has robust printing and sharing capabilities for both individual order receipts and sales reports, providing a more complete and professional user experience.
'''