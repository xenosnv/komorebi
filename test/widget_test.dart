import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komorebi/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('Komorebi opens on the message board', (tester) async {
    await dotenv.load(fileName: '.env');
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );

    await tester.pumpWidget(const KomorebiApp());
    expect(find.text('Komorebi'), findsOneWidget);
    expect(find.text('Ruang kecil untuk saling menguatkan'), findsOneWidget);
  });
}
