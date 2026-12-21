import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// A real, scannable QR code for [data] on a white plate (readers need the
/// quiet zone and dark-on-light, in both themes).
class MtQrMark extends StatelessWidget {
  const MtQrMark({required this.data, this.size = 112, super.key});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: Colors.white,
      child: QrImageView(
        data: data,
        padding: EdgeInsets.all(size * 0.06),
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF1E2121),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF1E2121),
        ),
        semanticsLabel: 'QR',
      ),
    );
  }
}
