import 'package:efin/shared/widgets/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FundSheet extends ConsumerStatefulWidget {
  const FundSheet({super.key});

  @override
  ConsumerState<FundSheet> createState() => _FundSheetState();
}

class _FundSheetState extends ConsumerState<FundSheet> {
  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [],
      ),
    );
  }
}
