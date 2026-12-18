import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_easy/models/customer.dart';
import 'package:invoice_easy/models/product.dart';
import 'package:invoice_easy/screens/customers_screen.dart';
import 'package:invoice_easy/screens/products_screen.dart';

void main() {
  testWidgets('customer form returns the entered customer fields', (
    tester,
  ) async {
    Customer? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<Customer>(
                  context: context,
                  builder: (_) => const CustomerFormDialog(),
                );
              },
              child: const Text('Open customer form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open customer form'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '  Acme Limited  ');
    await tester.enterText(fields.at(1), '+254700000000');
    await tester.enterText(fields.at(2), 'accounts@acme.test');
    await tester.enterText(fields.at(3), 'Nairobi');
    await tester.enterText(fields.at(4), 'P000000000A');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.name, 'Acme Limited');
    expect(result!.phone, '+254700000000');
    expect(result!.email, 'accounts@acme.test');
    expect(result!.address, 'Nairobi');
    expect(result!.taxId, 'P000000000A');
  });

  testWidgets('editing a catalogue item retains its existing model fields', (
    tester,
  ) async {
    ProductItem? result;
    final original = ProductItem(
      id: 'item-1',
      name: 'Consulting',
      type: ProductType.product,
      price: 1250,
      unit: 'hour',
      taxable: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<ProductItem>(
                  context: context,
                  builder: (_) => ProductFormDialog(initial: original),
                );
              },
              child: const Text('Open product form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open product form'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Updated consulting');
    await tester.enterText(find.byType(TextField).at(1), '1500.50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.id, original.id);
    expect(result!.name, 'Updated consulting');
    expect(result!.price, 1500.50);
    expect(result!.type, original.type);
    expect(result!.unit, original.unit);
    expect(result!.taxable, original.taxable);
  });
}
