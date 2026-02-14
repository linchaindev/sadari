import 'package:flutter/material.dart';
import '../models/ladder_model.dart';
import 'setup_screen.dart';

class ResultScreen extends StatelessWidget {
  final LadderModel model;
  const ResultScreen({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('최종 결과'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '게임 결과',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: model.playerCount,
              itemBuilder: (context, i) {
                final resultIndex = model.paths[i];
                final player = model.players[i];
                final result = model.results[resultIndex];
                final isWinner = result == '당첨' || result.contains('1등');

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: isWinner
                      ? theme.colorScheme.primaryContainer
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isWinner
                          ? theme.colorScheme.primary
                          : theme.colorScheme.secondaryContainer,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: isWinner
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      player,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isWinner
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        result,
                        style: TextStyle(
                          color: isWinner
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const SetupScreen()),
                      (route) => false,
                    ),
                    icon: const Icon(Icons.settings),
                    label: const Text('설정 변경'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SetupScreen(
                          initialPlayerCount: model.playerCount,
                          initialPlayers: model.players,
                          initialResults: model.results,
                        ),
                      ),
                      (route) => false,
                    ),
                    icon: const Icon(Icons.replay),
                    label: const Text('같은 설정으로 재시작'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
