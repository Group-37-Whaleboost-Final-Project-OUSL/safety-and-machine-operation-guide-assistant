import 'package:material_ui/material_ui.dart';

import 'ai_answering_page.dart';

/// Step-by-step conversation preview using the shared AI answering layout.
///
/// Wraps [AiAnsweringPage] with an editable procedure request, sequential
/// guided steps, confirmation reply handling, and per-step feedback actions.
class AiProcedurePage extends StatefulWidget {
  const AiProcedurePage({super.key});

  /// Named route path for navigating to this page.
  static const routeName = '/ai-procedure';

  @override
  State<AiProcedurePage> createState() => _AiProcedurePageState();
}

class _AiProcedurePageState extends State<AiProcedurePage> {
  // Editable placeholder user messages for the sample procedure walkthrough.
  String _request = 'Guide me to step by step procedure to remove the bowl';
  String _confirmation = 'yes';

  // Hidden after editing the initial request so stale steps are not shown.
  bool _showSampleProcedure = true;

  /// Opens a dialog to edit either the initial procedure request or the
  /// step confirmation reply.
  Future<void> _editMessage({required bool confirmation}) async {
    final original = confirmation ? _confirmation : _request;
    var draft = original;
    final formKey = GlobalKey<FormState>();

    final edited = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 22),
        title: Text(confirmation ? 'Edit reply' : 'Edit request'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: original,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Message',
              labelStyle: TextStyle(color: Color(0xFFCCCCCC)),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF999999)),
              ),
            ),
            onChanged: (value) => draft = value,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a message' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(draft.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Guard against unmounted context, cancellation, or no-op edits.
    if (!mounted || edited == null || edited == original) return;
    setState(() {
      if (confirmation) {
        _confirmation = edited;
      } else {
        _request = edited;
        // Clear the sample walkthrough when the underlying request changes.
        _showSampleProcedure = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AiAnsweringPage(
      conversationContent: Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Initial user request bubble.
            _MessageBubble(
              message: _request,
              widthFactor: 0.88,
              editTooltip: 'Edit procedure request',
              onEdit: () => _editMessage(confirmation: false),
            ),
            // Sample procedure flow, or fallback notice if the request was edited.
            if (_showSampleProcedure) ...[
              // Placeholder processing status indicator.
              const Padding(
                padding: EdgeInsets.fromLTRB(56, 6, 0, 12),
                child: Text(
                  'Processing ..........',
                  style: TextStyle(color: Color(0xFFE5E5E5), fontSize: 16),
                ),
              ),
              const _ProcedureStep(
                number: 1,
                instruction: 'Find the bowl',
                question: 'Did you complete the step 1 to move to next step?',
              ),
              const SizedBox(height: 6),
              // Compact user confirmation bubble for advancing to step 2.
              _MessageBubble(
                message: _confirmation,
                widthFactor: 0.36,
                editTooltip: 'Edit step confirmation',
                onEdit: () => _editMessage(confirmation: true),
              ),
              // Only advance to step 2 when the user confirms with "yes".
              if (_confirmation.toLowerCase() == 'yes') ...[
                const SizedBox(height: 52),
                const _ProcedureStep(
                  number: 2,
                  instruction: 'Remove the bowl using hand tool',
                  question: 'Did you complete the step 2 to move to next step?',
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Text(
                    'AI answers are not connected yet.',
                    style: TextStyle(color: Color(0xFFE5E5E5), fontSize: 17),
                  ),
                ),
            ] else
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text(
                  'AI answers are not connected yet.',
                  style: TextStyle(color: Color(0xFFE5E5E5), fontSize: 17),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Right-aligned rounded bubble displaying a user message with an edit button.
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.widthFactor,
    required this.editTooltip,
    required this.onEdit,
  });

  /// Message text prefixed with "You: ".
  final String message;

  /// Fractional width of the available row space occupied by this bubble.
  final double widthFactor;

  /// Accessibility label / tooltip for the edit icon button.
  final String editTooltip;

  /// Callback invoked when the edit icon button is tapped.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerRight,
      widthFactor: widthFactor,
      child: Container(
        constraints: const BoxConstraints(minHeight: 80),
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 0),
        decoration: BoxDecoration(
          color: const Color(0xBF999999),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'You: $message',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.3,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: editTooltip,
                // Keep the icon compact inside the bubble while retaining hit padding.
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(32),
                  padding: const EdgeInsets.all(4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onEdit,
                icon: const Icon(Icons.edit, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a single guided procedure step with instruction, follow-up prompt,
/// and action buttons. Each answer keeps its own feedback selection.
class _ProcedureStep extends StatefulWidget {
  const _ProcedureStep({
    required this.number,
    required this.instruction,
    required this.question,
  });

  /// 1-based step index displayed in the heading and tooltips.
  final int number;

  /// Actionable instruction text for this step.
  final String instruction;

  /// Confirmation question asking whether the user finished this step.
  final String question;

  @override
  State<_ProcedureStep> createState() => _ProcedureStepState();
}

class _ProcedureStepState extends State<_ProcedureStep> {
  // Tracks user rating: true (helpful), false (unhelpful), or null (unset).
  bool? _helpful;

  /// Displays a notice explaining that the shown step is placeholder content.
  void _showInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('About step ${widget.number}'),
        content: const Text(
          'This is the example procedure from the screen design. '
          'Live AI answers and source references are not connected yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Expose the step label as a heading for screen readers.
        Semantics(
          header: true,
          child: Text(
            'Step ${widget.number}:',
            style: const TextStyle(color: Color(0xFFE5E5E5), fontSize: 17),
          ),
        ),
        Text(
          widget.instruction,
          style: const TextStyle(
            color: Color(0xFFE5E5E5),
            fontSize: 17,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          widget.question,
          style: const TextStyle(
            color: Color(0xFFE5E5E5),
            fontSize: 17,
            height: 1.2,
          ),
        ),
        // Compact feedback, info, and read-aloud action row for this step.
        Align(
          alignment: Alignment.centerLeft,
          child: IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                minimumSize: const Size(34, 32),
                padding: const EdgeInsets.all(4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            child: Wrap(
              children: [
                // Thumbs-up toggles helpful feedback on/off.
                IconButton(
                  tooltip: 'Helpful step ${widget.number}',
                  color: const Color(0xFF999999),
                  iconSize: 20,
                  isSelected: _helpful == true,
                  icon: const Icon(Icons.thumb_up),
                  selectedIcon: const Icon(
                    Icons.thumb_up,
                    color: Color(0xFF73BCE5),
                  ),
                  onPressed: () => setState(() {
                    _helpful = _helpful == true ? null : true;
                  }),
                ),
                // Thumbs-down toggles unhelpful feedback on/off.
                IconButton(
                  tooltip: 'Unhelpful step ${widget.number}',
                  color: const Color(0xFF999999),
                  iconSize: 20,
                  isSelected: _helpful == false,
                  icon: const Icon(Icons.thumb_down),
                  selectedIcon: const Icon(
                    Icons.thumb_down,
                    color: Color(0xFF73BCE5),
                  ),
                  onPressed: () => setState(() {
                    _helpful = _helpful == false ? null : false;
                  }),
                ),
                IconButton(
                  tooltip: 'Step ${widget.number} information',
                  color: const Color(0xFF999999),
                  iconSize: 20,
                  icon: const Icon(Icons.info),
                  onPressed: _showInformation,
                ),
                // Read-aloud button (placeholder until TTS is integrated).
                IconButton(
                  tooltip: 'Read step ${widget.number} aloud',
                  color: const Color(0xFF999999),
                  iconSize: 20,
                  icon: const Icon(Icons.volume_up),
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Voice playback is not connected yet.'),
                        ),
                      );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
