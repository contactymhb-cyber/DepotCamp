import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/ui/chat_screen.dart';
import 'package:depotcamp_backoffice/ui/client_information.dart';
import 'package:depotcamp_backoffice/ui/widgets/client_anomalies_content.dart';
import 'package:depotcamp_backoffice/ui/widgets/client_offers_content.dart';
import 'package:depotcamp_backoffice/ui/widgets/client_scheduled_notifications_content.dart';
import 'package:flutter/material.dart';

class ClientDetailsContent extends StatefulWidget {
  final Client client;

  const ClientDetailsContent({super.key, required this.client});

  @override
  State<ClientDetailsContent> createState() => _ClientDetailsContentState();
}

class _ClientDetailsContentState extends State<ClientDetailsContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.blueAccent.withAlpha(20),
        bottom: TabBar(
          indicatorColor: Colors.blueAccent,
          padding: EdgeInsets.zero,
          indicatorSize: TabBarIndicatorSize.tab,
          controller: _tabController,
          labelPadding: EdgeInsets.zero,
          tabs: const [
            Tab(text: 'Information'),
            Tab(text: 'Chat'),
            Tab(text: 'Anomalies'),
            Tab(text: 'Offres'),
            Tab(text: 'Notifications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          ClientInformation(client: widget.client),
          ChatScreen(),
          ClientAnomaliesContent(client: widget.client),
          ClientOffersContent(client: widget.client),
          ClientScheduledNotificationsContent(client: widget.client),
        ],
      ),
    );
  }
}
