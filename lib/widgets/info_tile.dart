import 'package:flutter/material.dart';

import '../models/profile_info.dart';

class InfoTile extends StatelessWidget {
  final ProfileInfo info;

  const InfoTile({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(info.icon, color: theme.colorScheme.primary),
      title: Text(info.label, style: theme.textTheme.labelMedium),
      subtitle: Text(info.value, style: theme.textTheme.bodyLarge),
    );
  }
}
