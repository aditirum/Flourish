
import 'package:flutter/material.dart';

import 'flourish_tabs.dart';

class ResourceLibraryScreen extends StatelessWidget {
  final String conceptId;
  final String conceptTitle;

  const ResourceLibraryScreen({
    super.key,
    required this.conceptId,
    required this.conceptTitle,
  });

  @override
  Widget build(BuildContext context) {
    return const SmartResourceLibraryScreen();
  }
}
