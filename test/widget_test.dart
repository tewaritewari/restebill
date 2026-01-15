import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cafe_pos/main.dart';
import 'package:cafe_pos/providers/menu_provider.dart';
import 'package:cafe_pos/providers/order_provider.dart';

void main() {
  testWidgets('App shows title', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MenuProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const MyApp(),
      ),
    );

    expect(find.text('Tewari Say Cheese'), findsOneWidget);
  });
}
