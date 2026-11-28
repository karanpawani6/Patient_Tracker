import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/visit.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// FR-21, US-08: the patient gives a visit 1 to 5 stars and an optional
/// comment. A visit can be rated only once, so the dialog says so before
/// saving. Returns true when the rating was saved.
Future<bool> showRateVisitDialog(BuildContext context, Visit visit) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _RateVisitDialog(visit),
  );
  return saved ?? false;
}

class _RateVisitDialog extends StatefulWidget {
  final Visit visit;
  const _RateVisitDialog(this.visit);

  @override
  State<_RateVisitDialog> createState() => _RateVisitDialogState();
}

class _RateVisitDialogState extends State<_RateVisitDialog> {
  static const _words = ['Very poor', 'Poor', 'Okay', 'Good', 'Excellent'];

  int _rating = 0; // 0 = not chosen yet
  final _comment = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final comment = _comment.text.trim();
      await context.read<ApiService>().rateVisit(
            widget.visit.id,
            _rating,
            comment: comment.isEmpty ? null : comment,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = widget.visit;
    return AlertDialog(
      title: const Text('Rate this visit'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${Dates.displayDateTime(v.visitDate)} · Dr. ${v.doctorName}'),
            const SizedBox(height: 16),
            // Five large stars, easy to tap (NFR-14).
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    iconSize: 40,
                    tooltip: '$star of 5: ${_words[star - 1]}',
                    onPressed: _saving
                        ? null
                        : () {
                            setState(() {
                              _rating = star;
                            });
                          },
                    icon: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber.shade700,
                    ),
                  ),
              ],
            ),
            Center(
              child: Text(
                _rating == 0 ? 'Tap a star' : _words[_rating - 1],
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 2000,
              maxLines: 3,
            ),
            Text(
              'A visit can be rated only once. Your doctor does not see '
              'your rating; the hospital uses it to improve its service.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _rating == 0 || _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Submit rating'),
        ),
      ],
    );
  }
}

/// Stars for a rating, e.g. 4 → ★★★★☆. Used on visits and the admin page.
class StarRow extends StatelessWidget {
  final int rating;
  final double size;
  const StarRow(this.rating, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$rating out of 5 stars',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 1; star <= 5; star++)
              Icon(
                star <= rating ? Icons.star : Icons.star_border,
                size: size,
                color: Colors.amber.shade700,
              ),
          ],
        ),
      ),
    );
  }
}
