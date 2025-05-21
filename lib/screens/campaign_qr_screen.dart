import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zikr_app/models/campaign.dart';

class CampaignQRScreen extends StatelessWidget {
  final Campaign campaign;

  const CampaignQRScreen({Key? key, required this.campaign}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final qrData = campaign.isPublic
        ? 'zikr://campaign/${campaign.id}'
        : 'zikr://campaign/${campaign.id}?accessCode=${campaign.accessCode}';

    return Scaffold(
      appBar: AppBar(title: const Text('Share Campaign')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(campaign.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200.0,
              // You can add additional customization here
            ),

            const SizedBox(height: 16),
            const Text(
              'Scan this QR code to join the campaign',
            ),
            if (!campaign.isPublic) ...[
              const SizedBox(height: 16),
              Text('Access Code: ${campaign.accessCode}'),
            ],
          ],
        ),
      ),
    );
  }
}

