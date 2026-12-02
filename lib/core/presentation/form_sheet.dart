import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class Field {
  const Field(this.key, this.label,
      {this.type = TextInputType.text,
      this.required = true,
      this.date = false,
      this.options,
      this.suggestions,
      this.onAction,
      this.actionLabel,
      this.actionIcon});
  final String key, label;
  final Map<String, String>? options; // value -> label (must contain '')
  final Map<String, String>? suggestions;
  final Future<Map<String, String>?> Function(
      BuildContext, Map<String, String>)? onAction;
  final String? actionLabel;
  final IconData? actionIcon;
  final TextInputType type;
  final bool required, date;
}

const numType = TextInputType.numberWithOptions(decimal: true);

Future<Map<String, String>?> showFormSheet(BuildContext context,
    {required String title,
    required List<Field> fields,
    Map<String, String> initial = const {}}) {
  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FormSheet(title, fields, initial),
  );
}

class _FormSheet extends StatefulWidget {
  const _FormSheet(this.title, this.fields, this.initial);
  final String title;
  final List<Field> fields;
  final Map<String, String> initial;
  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _c = {
    for (final f in widget.fields)
      f.key: TextEditingController(text: widget.initial[f.key] ?? '')
  };

  Future<void> _pick(Field f) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_c[f.key]!.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) _c[f.key]!.text = d.toIso8601String().substring(0, 10);
  }

  Widget _dropdown(Field f) => DropdownButtonFormField<String>(
        value: f.options!.containsKey(_c[f.key]!.text)
            ? _c[f.key]!.text
            : f.options!.keys.first,
        isExpanded: true,
        items: [
          for (final o in f.options!.entries)
            DropdownMenuItem(value: o.key, child: Text(o.value)),
        ],
        onChanged: (v) => _c[f.key]!.text = v ?? '',
        decoration: InputDecoration(
          labelText: f.label,
        ),
      );

  Widget _autocomplete(Field f, AppLocalizations l10n) => Autocomplete<String>(
        initialValue: TextEditingValue(text: _c[f.key]!.text),
        optionsBuilder: (value) {
          final query = value.text.trim().toLowerCase();
          if (query.isEmpty) return const Iterable<String>.empty();
          return f.suggestions!.values
              .where((name) => name.toLowerCase().contains(query));
        },
        onSelected: (value) => _c[f.key]!.text = value,
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
            TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: f.type,
          onChanged: (value) => _c[f.key]!.text = value,
          onFieldSubmitted: (_) => onFieldSubmitted(),
          decoration: InputDecoration(
            labelText: f.required ? f.label : l10n.optionalField(f.label),
            suffixIcon: const Icon(Icons.person_search_outlined),
          ),
          validator: (value) => f.required && (value?.trim().isEmpty ?? true)
              ? l10n.requiredField
              : null,
        ),
      );

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(
          context, {for (final e in _c.entries) e.key: e.value.text.trim()});
    }
  }

  Future<void> _runAction(Field field) async {
    final update = await field.onAction!(
      context,
      {for (final entry in _c.entries) entry.key: entry.value.text.trim()},
    );
    if (update == null || !mounted) return;
    setState(() {
      for (final entry in update.entries) {
        _c[entry.key]?.text = entry.value;
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _c.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              for (final f in widget.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: f.options != null
                      ? _dropdown(f)
                      : f.suggestions != null
                          ? _autocomplete(f, l10n)
                          : TextFormField(
                              controller: _c[f.key],
                              readOnly: f.date,
                              keyboardType: f.type,
                              onTap: f.date ? () => _pick(f) : null,
                              decoration: InputDecoration(
                                labelText: f.required
                                    ? f.label
                                    : l10n.optionalField(f.label),
                                suffixIcon: f.date
                                    ? const Icon(Icons.calendar_today_outlined)
                                    : f.onAction == null
                                        ? null
                                        : IconButton(
                                            tooltip: f.actionLabel,
                                            onPressed: () => _runAction(f),
                                            icon: Icon(f.actionIcon ??
                                                Icons.more_horiz),
                                          ),
                              ),
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (f.required && t.isEmpty) {
                                  return l10n.requiredField;
                                }
                                if (f.type == numType &&
                                    t.isNotEmpty &&
                                    double.tryParse(t.replaceAll(',', '.')) ==
                                        null) {
                                  return l10n.invalidNumber;
                                }
                                return null;
                              },
                            ),
                ),
              const SizedBox(height: 4),
              FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                onPressed: _submit,
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

double dbl(String s) => double.parse(s.replaceAll(',', '.'));
