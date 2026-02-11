import 'package:flutter/material.dart';

import '../../../constants/Theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/drawer.dart';

enum DispenseOption { patientWise, unitWise }

class DispenseScreen extends StatefulWidget {
  const DispenseScreen({super.key});

  @override
  State<DispenseScreen> createState() => _DispenseScreenState();
}

class _DispenseScreenState extends State<DispenseScreen> {
  Future<DispenseOption?> _showDispenseOptionDialog(
    BuildContext context,
  ) async {
    final localText = AppLocalizations.of(context)!;
    DispenseOption? selected = DispenseOption.patientWise;
    return showDialog<DispenseOption?>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          // 👇 curved corners radius = 5
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          title: Column(
            children: [
               Text(localText.selectCategory),
              Divider(color: ArgonColors.border,)
            ],
          ),
          content: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<DispenseOption>(
                    title:  Text(localText.patientWise),
                    value: DispenseOption.patientWise,
                    groupValue: selected,
                    onChanged: (value) {
                      setLocalState(() => selected = value);
                    },
                  ),
                  RadioListTile<DispenseOption>(
                    title:  Text(localText.unitWise),
                    value: DispenseOption.unitWise,
                    groupValue: selected,
                    onChanged: (value) {
                      setLocalState(() => selected = value);
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(selected),
              child:  Text(localText.ok),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final items = [
      {'title': localText.drug, 'icon': 'asset/image/drug.png'},
      {'title': localText.consumable, 'icon': 'asset/image/sanitizer.png'},
      {'title':localText.equipment, 'icon': 'asset/image/chemical-analysis.png'},
      {'title': localText.other, 'icon': 'asset/image/note-book.png'},
    ];
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          iconTheme: IconThemeData(
            color: ArgonColors.white,
            size: 30,
          ),
          title: Text(
            localText.inventoryManagement,
            style: TextStyle(color: ArgonColors.white),
          ),
        ),
        body: Container(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    _showDispenseOptionDialog(context).then((selected) {
                    });
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        item['icon']!,
                        height: 48,
                        width: 48,
                        fit: BoxFit.contain,
                        color: ArgonColors.primary,
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          item['title']!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
