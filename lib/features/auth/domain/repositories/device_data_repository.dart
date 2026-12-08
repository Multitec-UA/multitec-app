// A port: the domain names it and the data layer fills it, so it stays a
// class even with one member.
// ignore_for_file: one_member_abstracts

import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';

/// What the app keeps on the device for the signed-in member.
abstract class DeviceDataRepository {
  /// Removes it, so the next member starts clean.
  Future<Result<Unit, Failure>> clear();
}
