import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/radius.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.label,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focus.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focus.removeListener(_rebuild);
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final value = _controller.text;
    final hasError = widget.errorText != null;
    final duration = WmMotion.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: WmType.caption.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: WmSpacing.sm),
        ],
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                children: List.generate(widget.length, (i) {
                  final active =
                      _focus.hasFocus &&
                      (i == value.length ||
                          (value.length == widget.length &&
                              i == widget.length - 1));
                  final borderColor = hasError
                      ? c.error
                      : active
                      ? c.primary
                      : c.border;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == widget.length - 1 ? 0 : WmSpacing.sm,
                      ),
                      child: AnimatedContainer(
                        duration: duration,
                        curve: WmMotion.curve,
                        constraints: const BoxConstraints(minHeight: 56),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.enabled
                              ? c.surface
                              : c.border.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(WmRadius.input),
                          border: Border.all(
                            color: borderColor,
                            width: active || hasError ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          i < value.length ? value[i] : '',
                          style: WmType.title.copyWith(
                            color: c.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Positioned.fill(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                cursorColor: Colors.transparent,
                style: const TextStyle(color: Colors.transparent),
                decoration: InputDecoration.collapsed(
                  hintText: widget.label ?? 'Verification code',
                  hintStyle: const TextStyle(color: Colors.transparent),
                ),
                onChanged: (v) {
                  widget.onChanged?.call(v);
                  if (v.length == widget.length) widget.onCompleted?.call(v);
                },
              ),
            ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: WmSpacing.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              widget.errorText!,
              style: WmType.caption.copyWith(color: c.error),
            ),
          ),
        ],
      ],
    );
  }
}
