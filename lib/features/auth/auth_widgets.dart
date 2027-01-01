import 'package:flutter/material.dart';

import '../../models/app_user.dart';

String? requiredField(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Không được để trống' : null;

String? phoneField(String? value) =>
    RegExp(r'^0\d{9}$').hasMatch(value?.trim() ?? '')
        ? null
        : 'Số điện thoại gồm 10 số, bắt đầu bằng 0';

class RolePicker extends StatelessWidget {
  const RolePicker({super.key, required this.value, required this.onChanged});

  final UserRole value;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<UserRole>(
      segments: const [
        ButtonSegment(value: UserRole.customer, label: Text('Khách')),
        ButtonSegment(value: UserRole.shopper, label: Text('Người đi chợ')),
      ],
      selected: {value},
      onSelectionChanged: (set) => onChanged(set.first),
    );
  }
}

class GenderPicker extends StatelessWidget {
  const GenderPicker({super.key, required this.value, required this.onChanged});

  final Gender value;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<Gender>(
      segments: const [
        ButtonSegment(value: Gender.male, label: Text('Nam')),
        ButtonSegment(value: Gender.female, label: Text('Nữ')),
      ],
      selected: {value},
      onSelectionChanged: (set) => onChanged(set.first),
    );
  }
}

/// Nút bấm có vòng xoay trong lúc đang xử lý.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.busy,
    required this.label,
    required this.onPressed,
  });

  final bool busy;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
