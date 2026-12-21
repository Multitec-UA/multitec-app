import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt_btn.dart';
import 'package:multitec_app/core/ui/components/mt/mt_dialog.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

import '../../../../helpers/pump_mt.dart';

/// A page with one button that opens the dialog built by [open].
Widget _opener(Future<void> Function(BuildContext context) open) => Scaffold(
  body: Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  ),
);

void main() {
  group('showMtConfirmDialog', () {
    Future<List<bool>> pumpConfirm(
      WidgetTester tester, {
      bool destructive = true,
    }) async {
      final results = <bool>[];
      await tester.pumpMt(
        _opener(
          (context) async => results.add(
            await showMtConfirmDialog(
              context: context,
              title: 'Cerrar sesión',
              content: '¿Seguro?',
              confirmText: 'Salir',
              destructive: destructive,
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('confirm returns true and closes', (tester) async {
      final results = await pumpConfirm(tester);
      expect(find.text('Cerrar sesión'), findsOneWidget);
      expect(find.text('¿Seguro?'), findsOneWidget);
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(results, [true]);
      expect(find.text('¿Seguro?'), findsNothing);
    });

    testWidgets('cancel returns false, with the default label', (tester) async {
      final results = await pumpConfirm(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(results, [false]);
      expect(find.text('¿Seguro?'), findsNothing);
    });

    testWidgets('a tap on the scrim closes it and returns false', (
      tester,
    ) async {
      final results = await pumpConfirm(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(results, [false]);
      expect(find.text('¿Seguro?'), findsNothing);
    });

    testWidgets('the confirm button is the danger one unless told otherwise', (
      tester,
    ) async {
      await pumpConfirm(tester);
      MtBtn btn(String label) =>
          tester.widget<MtBtn>(find.widgetWithText(MtBtn, label));
      expect(btn('Salir').kind, MtBtnKind.danger);
      expect(btn('Cancelar').kind, MtBtnKind.line);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await pumpConfirm(tester, destructive: false);
      expect(btn('Salir').kind, MtBtnKind.filled);
    });

    testWidgets('the box follows the design tokens in both themes', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final c = MtColors.of(brightness);
        final results = <bool>[];
        await tester.pumpMt(
          _opener(
            (context) async => results.add(
              await showMtConfirmDialog(
                context: context,
                title: 'Título',
                content: 'Cuerpo',
              ),
            ),
          ),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final dialog = tester.widget<Dialog>(find.byType(Dialog));
        expect(dialog.backgroundColor, c.inkRaised);
        final shape = dialog.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(14));
        expect(shape.side.color, c.line);
        expect(shape.side.width, 1);

        final title = tester.widget<Text>(find.text('Título'));
        expect(title.style!.fontSize, 20);
        expect(title.style!.fontWeight, FontWeight.w700);
        final body = DefaultTextStyle.of(tester.element(find.text('Cuerpo')));
        expect(body.style.fontSize, 16);
        expect(body.style.color, c.textDim);

        // The default confirm label.
        await tester.tap(find.text('Aceptar'));
        await tester.pumpAndSettle();
        expect(results, [true]);
      }
    });
  });

  group('showMtInfoDialog', () {
    testWidgets('shows the text and its one button closes it', (tester) async {
      var closed = false;
      await tester.pumpMt(
        _opener((context) async {
          await showMtInfoDialog(
            context: context,
            content: 'Escribe a la junta.',
            actionText: 'Entendido',
          );
          closed = true;
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe a la junta.'), findsOneWidget);
      expect(find.byType(MtBtn), findsOneWidget);
      expect(closed, isFalse);

      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe a la junta.'), findsNothing);
      expect(closed, isTrue);
    });

    testWidgets('a title is optional', (tester) async {
      await tester.pumpMt(
        _opener(
          (context) => showMtInfoDialog(
            context: context,
            title: 'Ayuda',
            content: 'Texto',
            actionText: 'Vale',
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Ayuda'), findsOneWidget);
    });
  });
}
