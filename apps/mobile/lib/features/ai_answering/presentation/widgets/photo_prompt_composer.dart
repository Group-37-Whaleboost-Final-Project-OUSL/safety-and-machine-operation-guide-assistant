import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Attached photo and question input shown after accepting a camera photo.
class PhotoPromptComposer extends StatefulWidget {
  const PhotoPromptComposer({
    super.key,
    required this.photo,
    required this.onRemove,
    required this.onSubmit,
  });

  final Uint8List photo;
  final VoidCallback onRemove;
  final ValueChanged<String> onSubmit;

  @override
  State<PhotoPromptComposer> createState() => _PhotoPromptComposerState();
}

class _PhotoPromptComposerState extends State<PhotoPromptComposer> {
  final _promptController = TextEditingController();

  void _submit() {
    final prompt = _promptController.text.trim();
    if (prompt.isNotEmpty) widget.onSubmit(prompt);
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xE6606C72), Color(0xE6525D62)],
        ),
        border: Border.all(color: const Color(0x336F7B81)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(
                    widget.photo,
                    width: 92,
                    height: 52,
                    fit: BoxFit.cover,
                    semanticLabel: 'Attached machinery photo',
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Remove photo',
                  onPressed: widget.onRemove,
                  color: const Color(0xFFCDD2D5),
                  iconSize: 18,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFC4CACD),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Question about photo',
                    child: TextField(
                      controller: _promptController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(
                        color: Color(0xFF303A40),
                        fontSize: 16,
                        height: 1.3,
                      ),
                      cursorColor: const Color(0xFF405D70),
                      decoration: const InputDecoration(
                        hintText: 'Listening................',
                        hintMaxLines: 1,
                        hintStyle: TextStyle(color: Color(0xFF8B959B)),
                        isDense: true,
                        contentPadding: EdgeInsets.fromLTRB(20, 14, 0, 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _promptController,
                  builder: (context, value, child) => IconButton(
                    tooltip: 'Send photo question',
                    onPressed: value.text.trim().isEmpty ? null : _submit,
                    color: const Color(0xFF405D70),
                    disabledColor: const Color(0xFF939DA3),
                    iconSize: 24,
                    icon: const Icon(Icons.send_rounded),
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
