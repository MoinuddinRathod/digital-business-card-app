import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../network/controllers/network_controller.dart';

class QRScanningScreen extends StatelessWidget {
  const QRScanningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: Center(
        child: SizedBox(
          height: 400,
          child: MobileScanner(
            onDetect: (capture) async {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                print(
                  "QR DATA :::::::: ____-----_____----____-----_____---->____-----_____---->>>>\n${barcode.rawValue ?? "No Data found in QR"}",
                );
                if (Get.isRegistered<NetworkController>()) {
                  await Get.find<NetworkController>().scanAndConnect(
                    qrString: '${barcode.rawValue ?? ""}',
                  );
                } else {
                  final networkController = Get.put(NetworkController());
                  await networkController.scanAndConnect(
                    qrString: '${barcode.rawValue ?? ""}',
                  );
                }
              }
            },
          ),
        ),
      ),
    );
  }
}
