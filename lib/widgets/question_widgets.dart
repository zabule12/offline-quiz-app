import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/option.dart';
import '../models/quiz_session_models.dart';

/// Answer selection widget for `multiple_choice` questions.
class MultipleChoiceAnswerView extends StatelessWidget {
  const MultipleChoiceAnswerView({
    super.key,
    required this.options,
    required this.selectedOptionId,
    required this.onSelect,
    this.showFeedback = false,
  });

  final List<Option> options;
  final int? selectedOptionId;
  final ValueChanged<Option> onSelect;
  final bool showFeedback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const labels = ['A', 'B', 'C', 'D', 'E', 'F'];

    if (options.isEmpty) {
      return const _MissingOptionsBanner();
    }

    return Column(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          Builder(
            builder: (context) {
              final opt = options[i];
              final isSelected = opt.id != null && opt.id == selectedOptionId;
              Color borderColor = colorScheme.outlineVariant;
              Color fillColor = colorScheme.surface;
              Widget? trailingIcon;

              if (showFeedback) {
                if (opt.isCorrect) {
                  borderColor = Colors.green;
                  fillColor = Colors.green.withValues(alpha: 0.08);
                  trailingIcon = const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                  );
                } else if (isSelected && !opt.isCorrect) {
                  borderColor = Colors.red;
                  fillColor = Colors.red.withValues(alpha: 0.08);
                  trailingIcon = const Icon(
                    Icons.cancel_rounded,
                    color: Colors.red,
                  );
                }
              } else if (isSelected) {
                borderColor = colorScheme.primary;
                fillColor = colorScheme.primaryContainer.withValues(alpha: 0.35);
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: fillColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: borderColor,
                      width: isSelected || (showFeedback && opt.isCorrect)
                          ? 1.8
                          : 1.0,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: showFeedback ? null : () => onSelect(opt),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: isSelected
                                ? colorScheme.primary
                                : colorScheme.surfaceContainerHighest,
                            foregroundColor: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            child: Text(
                              i < labels.length ? labels[i] : '${i + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt.optionText,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          if (trailingIcon != null) ...[
                            const SizedBox(width: 8),
                            trailingIcon,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Answer selection widget for `true_false` questions.
class TrueFalseAnswerView extends StatelessWidget {
  const TrueFalseAnswerView({
    super.key,
    required this.options,
    required this.selectedOptionId,
    required this.onSelect,
    this.showFeedback = false,
  });

  final List<Option> options;
  final int? selectedOptionId;
  final ValueChanged<Option> onSelect;
  final bool showFeedback;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const _MissingOptionsBanner();
    }

    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _TrueFalseButton(
              option: options[i],
              isSelected:
                  options[i].id != null && options[i].id == selectedOptionId,
              showFeedback: showFeedback,
              onTap: showFeedback ? null : () => onSelect(options[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _TrueFalseButton extends StatelessWidget {
  const _TrueFalseButton({
    required this.option,
    required this.isSelected,
    required this.showFeedback,
    required this.onTap,
  });

  final Option option;
  final bool isSelected;
  final bool showFeedback;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTrue = option.optionText.toLowerCase().contains('true');

    Color borderColor = colorScheme.outlineVariant;
    Color fillColor = colorScheme.surface;
    if (showFeedback) {
      if (option.isCorrect) {
        borderColor = Colors.green;
        fillColor = Colors.green.withValues(alpha: 0.10);
      } else if (isSelected && !option.isCorrect) {
        borderColor = Colors.red;
        fillColor = Colors.red.withValues(alpha: 0.10);
      }
    } else if (isSelected) {
      borderColor = colorScheme.primary;
      fillColor = colorScheme.primaryContainer.withValues(alpha: 0.45);
    }

    return Material(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              Icon(
                isTrue ? Icons.check_rounded : Icons.close_rounded,
                size: 28,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                option.optionText,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive pair-selection widget for `matching` questions.
class MatchingAnswerView extends StatelessWidget {
  const MatchingAnswerView({
    super.key,
    required this.item,
    required this.selectedAnswerText,
    required this.onChanged,
    this.showFeedback = false,
  });

  final QuizQuestionItem item;
  final String? selectedAnswerText;
  final ValueChanged<String> onChanged;
  final bool showFeedback;

  Map<String, String> _decodeSelections() {
    if (selectedAnswerText == null || selectedAnswerText!.trim().isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(selectedAnswerText!);
      if (decoded is Map) {
        return decoded.map(
          (k, v) => MapEntry(k.toString(), v.toString()),
        );
      }
    } catch (_) {}
    return {};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pairs = item.matchingPairs;
    if (pairs.isEmpty) return const _MissingOptionsBanner();

    final leftTerms = pairs.map((e) => e.$1).toList();
    // Use displayOptions order for right-side choices so they are shuffled.
    final rightChoices = item.displayOptions
        .map((o) => o.matchingPair?.$2)
        .whereType<String>()
        .toList();
    final canonicalMap = {for (final p in pairs) p.$1: p.$2};
    final currentMap = _decodeSelections();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Match each concept on the left with its corresponding description:',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        for (final left in leftTerms) ...[
          Builder(
            builder: (context) {
              final chosen = currentMap[left];
              final expected = canonicalMap[left];
              final isCorrect = chosen != null && chosen == expected;
              Color border = theme.colorScheme.outlineVariant;
              if (showFeedback) {
                border = isCorrect ? Colors.green : Colors.red;
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                  color: theme.colorScheme.surface,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      left,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue:
                          rightChoices.contains(chosen) ? chosen : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select match',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (final choice in rightChoices)
                          DropdownMenuItem(
                            value: choice,
                            child: Text(
                              choice,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                      ],
                      onChanged: showFeedback
                          ? null
                          : (val) {
                              if (val == null) return;
                              final updated = Map<String, String>.from(
                                currentMap,
                              )..[left] = val;
                              onChanged(jsonEncode(updated));
                            },
                    ),
                    if (showFeedback && !isCorrect && expected != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Correct match: $expected',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Interactive sequence-ordering widget for `ordering` questions.
class OrderingAnswerView extends StatelessWidget {
  const OrderingAnswerView({
    super.key,
    required this.item,
    required this.selectedAnswerText,
    required this.onChanged,
    this.showFeedback = false,
  });

  final QuizQuestionItem item;
  final String? selectedAnswerText;
  final ValueChanged<String> onChanged;
  final bool showFeedback;

  List<String> _currentOrder() {
    if (selectedAnswerText != null && selectedAnswerText!.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(selectedAnswerText!);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    return item.displayOptions.map((o) => o.optionText).toList();
  }

  void _swap(List<String> current, int a, int b) {
    final updated = List<String>.from(current);
    final temp = updated[a];
    updated[a] = updated[b];
    updated[b] = temp;
    onChanged(jsonEncode(updated));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = _currentOrder();
    final canonical = item.canonicalSequence;
    if (order.isEmpty) return const _MissingOptionsBanner();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Arrange the steps from first (1) to last (${order.length}):',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < order.length; i++) ...[
          Builder(
            builder: (context) {
              final stepText = order[i];
              final isPositionCorrect =
                  i < canonical.length && canonical[i] == stepText;
              Color border = theme.colorScheme.outlineVariant;
              if (showFeedback) {
                border = isPositionCorrect ? Colors.green : Colors.red;
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                  color: theme.colorScheme.surface,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(stepText, style: theme.textTheme.bodyMedium),
                    ),
                    if (!showFeedback) ...[
                      IconButton(
                        tooltip: 'Move up',
                        onPressed: i > 0 ? () => _swap(order, i, i - 1) : null,
                        icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Move down',
                        onPressed: i < order.length - 1
                            ? () => _swap(order, i, i + 1)
                            : null,
                        icon: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 20,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
        if (!showFeedback && selectedAnswerText == null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => onChanged(jsonEncode(order)),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Confirm current order'),
            ),
          ),
      ],
    );
  }
}

/// Text input widget for `fill_in_blank` questions.
class FillInBlankAnswerView extends StatefulWidget {
  const FillInBlankAnswerView({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.showFeedback = false,
    this.acceptedAnswers = const [],
  });

  final String? initialValue;
  final ValueChanged<String> onChanged;
  final bool showFeedback;
  final List<String> acceptedAnswers;

  @override
  State<FillInBlankAnswerView> createState() => _FillInBlankAnswerViewState();
}

class _FillInBlankAnswerViewState extends State<FillInBlankAnswerView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void didUpdateWidget(covariant FillInBlankAnswerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.initialValue ?? '';
    if (incoming != _controller.text &&
        oldWidget.initialValue != widget.initialValue) {
      _controller.text = incoming;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          enabled: !widget.showFeedback,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Type your answer',
            hintText: 'Enter the exact term or phrase',
            border: const OutlineInputBorder(),
            suffixIcon: !widget.showFeedback && _controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear answer',
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged('');
                    },
                  )
                : null,
          ),
          onChanged: widget.onChanged,
        ),
        if (widget.showFeedback && widget.acceptedAnswers.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Accepted answer: ${widget.acceptedAnswers.first}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

/// Multi-line concise response widget for `short_answer` questions.
class ShortAnswerInputView extends StatefulWidget {
  const ShortAnswerInputView({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.showFeedback = false,
    this.acceptedAnswers = const [],
  });

  final String? initialValue;
  final ValueChanged<String> onChanged;
  final bool showFeedback;
  final List<String> acceptedAnswers;

  @override
  State<ShortAnswerInputView> createState() => _ShortAnswerInputViewState();
}

class _ShortAnswerInputViewState extends State<ShortAnswerInputView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void didUpdateWidget(covariant ShortAnswerInputView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.initialValue ?? '';
    if (incoming != _controller.text &&
        oldWidget.initialValue != widget.initialValue) {
      _controller.text = incoming;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          enabled: !widget.showFeedback,
          minLines: 2,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: 'Short Answer',
            hintText: 'Write a concise academic response (1-2 sentences)...',
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
            suffixIcon: !widget.showFeedback && _controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear response',
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged('');
                    },
                  )
                : null,
          ),
          onChanged: widget.onChanged,
        ),
        if (widget.showFeedback && widget.acceptedAnswers.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Key expected concept: ${widget.acceptedAnswers.first}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

/// Animated validation feedback showing a scaling green check on success
/// or a shaking red X on incorrect answers.
class AnimatedValidationFeedback extends StatefulWidget {
  const AnimatedValidationFeedback({
    super.key,
    required this.isCorrect,
    required this.title,
    this.explanation = '',
  });

  final bool isCorrect;
  final String title;
  final String explanation;

  @override
  State<AnimatedValidationFeedback> createState() =>
      _AnimatedValidationFeedbackState();
}

class _AnimatedValidationFeedbackState extends State<AnimatedValidationFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedValidationFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCorrect != widget.isCorrect ||
        oldWidget.title != widget.title) {
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOk = widget.isCorrect;

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final double dx = isOk
            ? 0
            : math.sin(_anim.value * math.pi * 4) * 7 * (1 - _anim.value);
        final double scale = isOk
            ? (0.94 + 0.06 * Curves.easeOutBack.transform(_anim.value))
            : 1.0;

        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isOk
              ? Colors.green.withValues(alpha: 0.11)
              : Colors.red.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOk ? Colors.green.shade600 : Colors.red.shade600,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isOk ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: isOk ? Colors.green.shade700 : Colors.red.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isOk ? Colors.green.shade900 : Colors.red.shade900,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.explanation,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Displays optional offline question image media stored in `assets/images/`.
class QuestionMediaCard extends StatelessWidget {
  const QuestionMediaCard({super.key, required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          height: 170,
          width: double.infinity,
          errorBuilder: (_, _, _) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.image_not_supported_outlined),
                SizedBox(width: 8),
                Text('Offline diagram preview unavailable'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MissingOptionsBanner extends StatelessWidget {
  const _MissingOptionsBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.amber),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'No answer options are available for this question. You can skip it safely.',
            ),
          ),
        ],
      ),
    );
  }
}
