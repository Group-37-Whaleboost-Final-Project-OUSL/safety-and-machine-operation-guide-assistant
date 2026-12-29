import 'package:material_ui/material_ui.dart';

import 'ai_answering_page.dart';

/// Example conversation matching the AI answering conversation design.
///
/// Wraps [AiAnsweringPage] with sample question bubbles, an AI answer,
/// inline question editing, and feedback/playback placeholder actions.
class AiConversationPage extends StatefulWidget {
  const AiConversationPage({super.key});

  /// Named route path for navigating to this page.
  static const routeName = '/ai-conversation';

  @override
  State<AiConversationPage> createState() => _AiConversationPageState();
}

class _AiConversationPageState extends State<AiConversationPage> {
  // Editable placeholder prompts shown in the sample conversation.
  String _question = 'what is the Purifier bowl?';
  String _followUp = 'Then why it is important?';

  // Hidden after editing the first question so stale answers are not shown.
  bool _showSampleAnswer = true;

  // Tracks user rating: true (helpful), false (unhelpful), or null (unset).
  bool? _helpful;

  // Static sample response used until the live AI backend is connected.
  static const _sampleAnswer =
      'The Purifier bowl is a component of the separator system. '
      'It is designed to separate liquid phases by utilizing the centrifugal '
      'force. The bowl has two liquid outlets, and the process liquid flows '
      'through the distributor to the interspaces between the bowl discs. '
      'The heavy phase and any solids move along the underside of the bowl '
      'discs towards the periphery of the bowl, where the solids settle on '
      'the bowl wall.';

  /// Opens a dialog allowing the user to edit either the initial or follow-up
  /// question.
  Future<void> _editQuestion({required bool followUp}) async {
    final original = followUp ? _followUp : _question;
    var draft = original;
    final formKey = GlobalKey<FormState>();

    final edited = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 22),
        title: const Text('Edit question'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: original,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Question',
              labelStyle: TextStyle(color: Color(0xFFCCCCCC)),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF999999)),
              ),
            ),
            onChanged: (value) => draft = value,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a question' : null,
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
      if (followUp) {
        _followUp = edited;
      } else {
        _question = edited;
        // An edited question must not retain an answer to the old question.
        _showSampleAnswer = false;
        _helpful = null;
      }
    });
  }

  // Displays a notice explaining that the shown answer is placeholder content.
  void _showAnswerInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About this answer'),
        content: const Text(
          'This is the example answer from the screen design. '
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
    return AiAnsweringPage(
      conversationContent: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Initial user question bubble.
            _QuestionBubble(
              question: _question,
              editTooltip: 'Edit first question',
              onEdit: () => _editQuestion(followUp: false),
            ),
            // Placeholder status indicator shown while displaying the sample answer.
            if (_showSampleAnswer)
              const Padding(
                padding: EdgeInsets.fromLTRB(40, 6, 0, 12),
                child: Text(
                  'Processing ..........',
                  style: TextStyle(color: Color(0xFFE5E5E5), fontSize: 16),
                ),
              )
            else
              const SizedBox(height: 16),
            // AI response text, or fallback notice after editing the first question.
            Text(
              _showSampleAnswer
                  ? _sampleAnswer
                  : 'AI answers are not connected yet.',
              style: const TextStyle(
                color: Color(0xFFE5E5E5),
                fontSize: 17,
                height: 1.2,
              ),
            ),
            // Feedback, info, and read-aloud actions for the active sample answer.
            if (_showSampleAnswer)
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  children: [
                    // Thumbs-up toggles helpful feedback on/off.
                    IconButton(
                      tooltip: 'Helpful answer',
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
                      tooltip: 'Unhelpful answer',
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
                      tooltip: 'Answer information',
                      color: const Color(0xFF999999),
                      iconSize: 20,
                      icon: const Icon(Icons.info),
                      onPressed: _showAnswerInformation,
                    ),
                    // Read-aloud button (placeholder until TTS is integrated).
                    IconButton(
                      tooltip: 'Read answer aloud',
                      color: const Color(0xFF999999),
                      iconSize: 20,
                      icon: const Icon(Icons.volume_up),
                      onPressed: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Voice playback is not connected yet.',
                              ),
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            // Follow-up user question bubble.
            _QuestionBubble(
              question: _followUp,
              editTooltip: 'Edit follow-up question',
              onEdit: () => _editQuestion(followUp: true),
            ),
          ],
        ),
      ),
    );
  }
}

/// Right-aligned rounded bubble displaying a user question with an edit button.
class _QuestionBubble extends StatelessWidget {
  const _QuestionBubble({
    required this.question,
    required this.editTooltip,
    required this.onEdit,
  });

  /// Question text prefixed with "You: ".
  final String question;

  /// Accessibility label / tooltip for the edit icon button.
  final String editTooltip;

  /// Callback invoked when the edit icon button is tapped.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    // Cap width at 88% so user bubbles stay visually distinct from full-width answers.
    return FractionallySizedBox(
      widthFactor: 0.88,
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 0),
        decoration: BoxDecoration(
          color: const Color(0xBF999999),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'You: $question',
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
                icon: const Icon(Icons.edit, color: Colors.white, size: 24),
                onPressed: onEdit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
