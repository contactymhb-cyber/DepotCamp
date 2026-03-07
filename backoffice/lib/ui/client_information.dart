import "package:depotcamp_backoffice/environment.dart";
import "package:depotcamp_backoffice/repository/client.dart";
import "package:depotcamp_backoffice/state/client/client_cubit.dart";
import "package:depotcamp_backoffice/ui/widgets/client_mode_settings.dart";
import "package:depotcamp_backoffice/ui/widgets/contact_info_section.dart";
import "package:depotcamp_backoffice/ui/widgets/notification_section.dart";
import "package:depotcamp_backoffice/ui/widgets/pricing_section.dart";
import "package:depotcamp_backoffice/ui/widgets/referral_section.dart";
import "package:depotcamp_backoffice/ui/widgets/status_section.dart";
import "package:depotcamp_backoffice/ui/widgets/vehicle_info_section.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

class ClientInformation extends StatelessWidget {
  const ClientInformation({required this.client, super.key});

  final Client client;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusSection(),
                  SizedBox(height: 24),
                  VehicleInfoSection(client: client),
                  SizedBox(height: 24),
                  PricingSection(
                    sellPrice: client.sellPrice.toString(),
                    offerPrice: client.immediateSellPrice.toString(),
                    marketPrice: client.marketPrice?.toString(),
                    onUpdateOfferPrice: (double newPrice) async {
                      await context
                          .read<ClientCubit>()
                          .updateImmediateSellOffer(
                            context.read<Environment>(),
                            client,
                            newPrice,
                          );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  ContactInfoSection(client: client),
                  const SizedBox(height: 24),
                  ReferralSection(client:client),
                  const SizedBox(height: 24),
                  ClientModeSettings(client: client),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const NotificationSection(),
      ],
    ),
  );
}
