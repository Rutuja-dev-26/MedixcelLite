import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/inventory_management/Intend/IntendRequest.dart';

import '../../../constants/Theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/drawer.dart';
import 'IntendRequestList.dart';

enum DispenseOption { patientWise, unitWise }

class intendScreen extends StatefulWidget {
  const intendScreen({super.key});

  @override
  State<intendScreen> createState() => _intendScreenState();
}

class _intendScreenState extends State<intendScreen> {


  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final items = [
      {'title': localText.intendRequest, 'icon': 'asset/image/drug.png'},
      {'title': localText.intendRequestList, 'icon': 'asset/image/cbac.png'},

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
            localText.indents,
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
                    if (index == 0) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>IntendRequestScreen(),
                        ),
                      );
                    }
                    else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ViewIndentRequestsScreen(),
                        ),
                      );
                    }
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
