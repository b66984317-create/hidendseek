// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hide_and_seek/widgets/finished_actions_panel.dart';

void main() {
  testWidgets(
    'finished actions stay visible and tappable at small and large sizes',
    (
      tester,
    ) async {
      final view = tester.view;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
      view.devicePixelRatio = 1;

      var playAgainTaps = 0;
      var returnTaps = 0;
      const sizes = [Size(320, 480), Size(1440, 900)];

      for (var i = 0; i < sizes.length; i++) {
        final size = sizes[i];
        view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: FinishedActionsPanel(
                  hostPresent: true,
                  isHost: true,
                  busy: false,
                  onPlayAgain: () => playAgainTaps++,
                  onReturnToLobby: () => returnTaps++,
                  onGoHome: () {},
                ),
              ),
            ),
          ),
        );

        final playButton = find.text('Play again');
        final returnButton = find.text('Return to lobby');
        final playButtonSurface = find.ancestor(
          of: playButton,
          matching: find.byType(FilledButton),
        );
        final returnButtonSurface = find.ancestor(
          of: returnButton,
          matching: find.byType(OutlinedButton),
        );
        expect(playButton, findsOneWidget);
        expect(returnButton, findsOneWidget);
        expect(playButtonSurface, findsOneWidget);
        expect(returnButtonSurface, findsOneWidget);
        for (final finder in [playButtonSurface, returnButtonSurface]) {
          final rect = tester.getRect(finder);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(size.width));
          expect(rect.bottom, lessThanOrEqualTo(size.height));
        }

        await tester.tap(playButton);
        await tester.tap(returnButton);
        expect(playAgainTaps, i + 1);
        expect(returnTaps, i + 1);
      }
    },
  );
}
