import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../models/user_profile.dart';

/// Shared form for onboarding and editing the profile.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  final UserProfile? initial;
  final String submitLabel;
  final Future<void> Function(UserProfile profile) onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _age;
  late Sex _sex;
  late TrainingGoal _goal;
  late Experience _experience;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.name ?? '');
    _height = TextEditingController(text: _num(p?.heightCm));
    _weight = TextEditingController(text: _num(p?.weightKg));
    _age = TextEditingController(text: p?.age?.toString() ?? '');
    _sex = p?.sex ?? Sex.unspecified;
    _goal = p?.goal ?? TrainingGoal.buildMuscle;
    _experience = p?.experience ?? Experience.newcomer;
  }

  static String _num(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _age.dispose();
    super.dispose();
  }

  String? _range(String? v, double min, double max, String label) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final n = double.tryParse(v.replaceAll(',', '.'));
    if (n == null || n < min || n > max) {
      return 'Enter a $label between ${min.toInt()} and ${max.toInt()}';
    }
    return null;
  }

  double? _parse(String v) =>
      v.trim().isEmpty ? null : double.tryParse(v.replaceAll(',', '.'));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final base = widget.initial ??
        UserProfile(name: '', programmeStart: startOfWeek(DateTime.now()));
    final profile = UserProfile(
      name: _name.text.trim(),
      heightCm: _parse(_height.text),
      weightKg: _parse(_weight.text),
      age: _parse(_age.text)?.round(),
      sex: _sex,
      goal: _goal,
      experience: _experience,
      programmeStart: base.programmeStart,
      defaultRestSeconds: base.defaultRestSeconds,
      notificationsEnabled: base.notificationsEnabled,
    );
    await widget.onSubmit(profile);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final decimal = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    ];
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Tell us what to call you' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _height,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: decimal,
                  decoration: const InputDecoration(
                    labelText: 'Height',
                    suffixText: 'cm',
                  ),
                  validator: (v) => _range(v, 100, 250, 'height'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _weight,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: decimal,
                  decoration: const InputDecoration(
                    labelText: 'Weight',
                    suffixText: 'kg',
                  ),
                  validator: (v) => _range(v, 30, 300, 'weight'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Age'),
                  validator: (v) => _range(v, 13, 100, 'age'),
                ),
              ),
            ],
          ),
          _label('Sex (for calorie estimates)'),
          _chips<Sex>(Sex.values, _sex, (v) => v.label,
              (v) => setState(() => _sex = v)),
          _label('Main goal'),
          _chips<TrainingGoal>(TrainingGoal.values, _goal, (v) => v.label,
              (v) => setState(() => _goal = v)),
          _label('Training experience'),
          _chips<Experience>(Experience.values, _experience, (v) => v.label,
              (v) => setState(() => _experience = v)),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
      );

  Widget _chips<T>(List<T> values, T selected, String Function(T) label,
      ValueChanged<T> onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == selected,
            showCheckmark: false,
            selectedColor: AppColors.accentSoft,
            side: BorderSide(
              color: v == selected ? AppColors.accent : AppColors.border,
            ),
            onSelected: (_) => onSelect(v),
          ),
      ],
    );
  }
}
