import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// زرّا "اقتباس" و "AI" أسفل المحرر
class EditorActionButtons extends StatelessWidget {
  final bool loadingQuote;
  final bool aiLoading;
  final VoidCallback onQuote;
  final VoidCallback onImprove;

  const EditorActionButtons({
    super.key,
    required this.loadingQuote,
    required this.aiLoading,
    required this.onQuote,
    required this.onImprove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: loadingQuote ? null : onQuote,
            icon: loadingQuote
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.format_quote),
            label: Text(t(context, 'quote')),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 55)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: aiLoading ? null : onImprove,
            icon: const Icon(Icons.auto_awesome),
            label: Text(aiLoading ? '...' : 'AI'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 55)),
          ),
        ),
      ],
    );
  }
}
