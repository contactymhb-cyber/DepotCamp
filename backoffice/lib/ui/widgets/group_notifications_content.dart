import 'package:flutter/material.dart';

import 'notification_form_widget.dart';
import 'notification_history_widget.dart';

class GroupNotificationsContent extends StatelessWidget {
  const GroupNotificationsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Fixed top section with form
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: NotificationFormWidget(),
          ),
        ),
        // Scrollable history section
        const Expanded(child: NotificationHistoryWidget()),
      ],
    );
  }
}
