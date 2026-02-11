import 'package:flutter/material.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart'; // optional, for your theme colors

class ComingSoonScreen extends StatelessWidget {
  final String title;

  const ComingSoonScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: ArgonColors.primary,
        foregroundColor: Colors.white,
      ),
      body:  Center(
        child: Text(
          localText.comingSoon,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,color:ArgonColors.muted,),
        ),
      ),
    );
  }
}
