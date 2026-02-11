import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/inventory_management/Advocacy/advocacyScreen.dart';
import 'package:medixcellite/presentation/inventory_management/Dispense/dispenseScreen.dart';
import 'package:medixcellite/presentation/inventory_management/Intend/intendScreen.dart';

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/drawer.dart';
import '../staff_management/staff_attendance.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final items = [
      {'title': localText.dispense, 'icon': 'asset/image/prescription.png'},
      {'title': localText.advocacy, 'icon': 'asset/image/conversation.png'},
      {'title': localText.indents, 'icon': 'asset/image/right-indent.png'},
    ];
    return
       SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ArgonColors.primary,
            iconTheme: IconThemeData(color: ArgonColors.white,size: 30), // <-- makes drawer icon white
            title: Text(localText.inventoryManagement,style: TextStyle(color: ArgonColors.white),),
          ),
          drawer: ArgonDrawer(currentPage: localText.inventoryManagement),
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
                            builder: (context) =>DispenseScreen(),
                          ),
                        );
                      } else if (index == 1)  {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdvocacyFormScreen(),
                          ),
                        );
                      }
                      else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => intendScreen(),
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
