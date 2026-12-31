import 'package:flutter/material.dart';

/// حقل بحث في الأصناف: اختيار أي من الكودين أو الاسم يملأ الباقي
class ItemField extends StatefulWidget {
  const ItemField({
    super.key,
    required this.column,
    required this.controllers,
    required this.items,
    required this.enabled,
    required this.label,
    this.validator,
  });

  /// 0 كود درايف ، 1 كود JD ، 2 اسم الصنف
  final int column;
  final List<TextEditingController> controllers;
  final List<List<String>> items;
  final bool enabled;
  final String label;
  final FormFieldValidator<String>? validator;

  @override
  State<ItemField> createState() => _ItemFieldState();
}

class _ItemFieldState extends State<ItemField> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _fill(List<String> item) {
    for (var i = 0; i < 3; i++) {
      widget.controllers[i].text = item[i];
    }
  }

  void _onChanged(String text) {
    final value = text.trim().toLowerCase();
    final exact = widget.items
        .where((r) => r[widget.column].toLowerCase() == value)
        .toList();
    if (value.isNotEmpty && exact.length == 1) {
      for (var i = 0; i < 3; i++) {
        if (i != widget.column) widget.controllers[i].text = exact.first[i];
      }
      return;
    }
    // الحقول الأخرى تخص صنفاً لم يعد مطابقاً لما كُتب
    final current = widget.controllers;
    final stale = widget.items.any((r) => [0, 1, 2]
        .where((i) => i != widget.column)
        .every((i) => current[i].text == r[i]));
    if (stale) {
      for (var i = 0; i < 3; i++) {
        if (i != widget.column) current[i].clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<List<String>>(
      textEditingController: widget.controllers[widget.column],
      focusNode: _focus,
      displayStringForOption: (r) => r[widget.column],
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty || !widget.enabled) return const [];
        return widget.items
            .where((r) => r[widget.column].toLowerCase().contains(q))
            .take(30);
      },
      onSelected: _fill,
      fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
        controller: controller,
        focusNode: focus,
        enabled: widget.enabled,
        validator: widget.validator,
        onChanged: _onChanged,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.search_rounded, size: 18),
          suffixIcon: widget.enabled
              ? IconButton(
                  tooltip: 'لا يوجد',
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  onPressed: () => controller.text = 'لا يوجد',
                )
              : null,
          fillColor: widget.enabled ? null : const Color(0xFFF0F3F6),
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          elevation: 6,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260, maxWidth: 360),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final r in options)
                  ListTile(
                    dense: true,
                    title: Text(r[2]),
                    subtitle: Text('درايف: ${r[0]}  |  JD: ${r[1]}'),
                    onTap: () => onSelected(r),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
