import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../utils/phone_helper.dart';

/// Nomor telepon yang disamarkan secara default, dengan tombol show/hide.
class MaskedPhoneText extends StatefulWidget {
  const MaskedPhoneText({
    super.key,
    required this.phone,
    this.style,
    this.compact = false,
  });

  final String phone;
  final TextStyle? style;

  /// Memperkecil ikon dan tombol untuk ruang sempit.
  final bool compact;

  @override
  State<MaskedPhoneText> createState() => _MaskedPhoneTextState();
}

class _MaskedPhoneTextState extends State<MaskedPhoneText> {
  bool _isVisible = false;

  @override
  void didUpdateWidget(MaskedPhoneText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nomor lain tidak boleh ikut terbuka saat state dipakai ulang.
    if (oldWidget.phone != widget.phone) _isVisible = false;
  }

  @override
  Widget build(BuildContext context) {
    // Data tanpa nomor (kosong atau '-') tidak perlu disamarkan.
    if (!widget.phone.contains(RegExp(r'\d'))) {
      return Text(AppStrings.noPhone, style: widget.style);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            _isVisible ? widget.phone : PhoneHelper.maskPhone(widget.phone),
            style: widget.style,
          ),
        ),
        IconButton(
          onPressed: () => setState(() => _isVisible = !_isVisible),
          tooltip: _isVisible
              ? AppStrings.hidePhoneTooltip
              : AppStrings.showPhoneTooltip,
          iconSize: widget.compact ? 18 : 24,
          visualDensity: widget.compact ? VisualDensity.compact : null,
          icon: Icon(
            _isVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ],
    );
  }
}
