import 'package:flutter/material.dart';

import '../../../constants/Theme.dart';
import '../../../l10n/app_localizations.dart';

class ViewIndentRequestsScreen extends StatelessWidget {
  const ViewIndentRequestsScreen({super.key});

  // Dummy static list (will be replaced with API response later)
  final List<Map<String, dynamic>> indentRequests = const [
    {
      "name": "Item A",
      "tpr": "10/3/7",
      "date": "2025-08-20",
      "status": "Rejected",
    },
    {
      "name": "Item B",
      "tpr": "20/5/15",
      "date": "2025-08-22",
      "status": "Partially Approved",
    },
    {
      "name": "Item C",
      "tpr": "15/0/15",
      "date": "2025-08-25",
      "status": "Fully Approved",
    },
    {
      "name": "Item D",
      "tpr": "12/12/0",
      "date": "2025-08-23",
      "status": "In Request",
    },
  ];

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Rejected":
        return Colors.red;
      case "Partially Approved":
        return Colors.yellow;
      case "Fully Approved":
        return Colors.green;
      case "In Request":
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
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
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          elevation: 3,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header legend
                 Text(localText.tprNote,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red),
                ),
                const SizedBox(height: 4),
                 Text(
                 localText.statusNote,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red),
                ),
                const SizedBox(height: 8),

                // Legends grid (2x2)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 30, // adjust spacing between columns
                  childAspectRatio: 4,  // controls row height
                  children: [
                    _buildLegend(Colors.red, localText.legendRejected),
                    _buildLegend(Colors.yellow, localText.legendPartiallyApproved),
                    _buildLegend(Colors.purple, localText.legendInRequest),
                    _buildLegend(Colors.green,localText.legendFullyApproved),
                  ],
                ),


                Divider(height: 20, thickness: 0.5, color: ArgonColors.border,),

                // Table header
                Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children:  [
                      Expanded(
                          flex: 2,
                          child: Text(localText.name,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 2,
                          child: Text(localText.tpr,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 2,
                          child: Text(localText.reqDate,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 1,
                          child: Text(localText.status,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 1,
                          child: Text(localText.action,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // List Data
                Expanded(
                  child: ListView.builder(
                    itemCount: indentRequests.length,
                    itemBuilder: (context, index) {
                      final item = indentRequests[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                                color: Colors.grey.shade300, width: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(flex: 2, child: Text(item["name"])),
                            Expanded(flex: 2, child: Text(item["tpr"])),
                            Expanded(flex: 2, child: Text(item["date"])),
                            Expanded(
                              flex: 1,
                              child: Icon(
                                Icons.circle,
                                size: 16,
                                color: _getStatusColor(item["status"]),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: IconButton(
                                icon: const Icon(Icons.visibility,
                                    color: Colors.blue),
                                onPressed: () {
                                  // Handle view action
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
