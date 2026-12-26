import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadeed/core/l10n/app_localizations.dart';
import 'package:hadeed/core/providers/app_providers.dart';
import 'package:hadeed/core/theme/app_theme.dart';
import 'package:hadeed/domain/models/models.dart';
import 'package:hadeed/features/home/home_screen.dart';

void main() {
  testWidgets('renders Arabic RTL by default and switches to English LTR',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        activeWorkoutProvider.overrideWith((ref) async => null),
        weeklyWorkoutCountProvider.overrideWith((ref) async => 3),
        templatesProvider.overrideWith(() => _FakeTemplatesNotifier()),
        lastBackupDateProvider.overrideWith((ref) async => DateTime.now()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeScreen(onOpenTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('حديد'), findsOneWidget);
    expect(find.text('ابدأ تمرين فاضي'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('حديد'))),
      TextDirection.rtl,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeScreen(onOpenTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hadeed'), findsOneWidget);
    expect(find.text('Start Empty Workout'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Hadeed'))),
      TextDirection.ltr,
    );
  });
}

class _FakeTemplatesNotifier extends TemplatesNotifier {
  @override
  Future<List<WorkoutTemplate>> build() async => const [];
}
