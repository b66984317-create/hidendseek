// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class FinishedActionsPanel extends StatelessWidget {
  const FinishedActionsPanel({
    required this.hostPresent,
    required this.isHost,
    required this.busy,
    required this.onPlayAgain,
    required this.onReturnToLobby,
    required this.onGoHome,
    this.error,
    super.key,
  });

  final bool hostPresent;
  final bool isHost;
  final bool busy;
  final VoidCallback onPlayAgain;
  final VoidCallback onReturnToLobby;
  final VoidCallback onGoHome;
  final String? error;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth.clamp(0.0, 440.0)
          : 440.0;
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: SizedBox(
            width: width,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xff1c2a22),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xff526459)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hostPresent) ...[
                    const Text(
                      'The host has left this room.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xfff5f2e8),
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: onGoHome,
                      child: const Text('Go to home'),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: busy || !isHost ? null : onPlayAgain,
                            child: Text(
                              isHost ? 'Play again' : 'Waiting for host',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: busy ? null : onReturnToLobby,
                            child: const Text(
                              'Return to lobby',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xfff08080)),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
