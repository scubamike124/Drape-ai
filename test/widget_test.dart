import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse/app.dart';

void main() {
  testWidgets('App boots to the landing page', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DrapeApp()));
    await tester.pump();

    // Landing hero + CTA are present.
    expect(find.text('Drape'), findsWidgets);
    expect(find.textContaining('Snap a photo.'), findsOneWidget);
    expect(find.text('Sign up — it’s free'), findsOneWidget);
  });
}
