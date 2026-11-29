import 'package:flutter/widgets.dart';
import 'package:multitec_app/core/ui/components/mt/mt_side_rail.dart';
import 'package:multitec_app/core/ui/components/mt/mt_wide_frame.dart';

/// Window classes of the app (DESKTOP.md §1). Phone and tablet keep the
/// bottom bar; the three desktop sizes get the side rail and the 12-column
/// grid.
enum MtSize { phone, tablet, desktopS, desktopM, desktopL }

/// Numbers of the desktop layout system (DESKTOP.md §2).
abstract final class MtLayout {
  /// From this width the app is a desktop (side rail, grid). One source:
  /// the rail and the tablet frame use the same number.
  static const double desktop = mtRailBreakpoint;

  /// Desktop M: bigger padding and page title.
  static const double desktopM = 1280;

  /// Desktop L: the column stops growing well before this.
  static const double desktopL = 1600;

  /// The splits switch from 6/6 to 7/5 here.
  static const double wide = 1440;

  static const double railWidth = 248;
  static const double gutter = 24;
  static const int columns = 12;

  /// 12 x 72 + 11 x 24.
  static const double maxContent = 1128;

  /// 8 columns: detail screens and forms.
  static const double readingWidth = 744;

  /// Body paragraphs inside the reading column (68 characters).
  static const double paragraph = 640;

  static const double padS = 32;
  static const double padM = 48;
  static const double topS = 32;
  static const double topM = 40;
  static const double bottom = 64;

  /// Largest button on a desktop (DK1-7).
  static const double buttonMax = 360;
  static const double buttonMin = 160;
}

MtSize mtSizeFor(double width) {
  if (width < 600) return MtSize.phone;
  if (width < MtWideFrame.desktop) return MtSize.tablet;
  if (width < MtLayout.desktopM) return MtSize.desktopS;
  if (width < MtLayout.desktopL) return MtSize.desktopM;
  return MtSize.desktopL;
}

extension MtSizeX on BuildContext {
  MtSize get mtSize => mtSizeFor(MediaQuery.sizeOf(this).width);

  /// The window has the side rail (>= 1024 px).
  bool get isDesktop => MediaQuery.sizeOf(this).width >= MtLayout.desktop;

  /// Desktop M or L (>= 1280 px): 48 padding, 34 px page title.
  bool get isDesktopM => MediaQuery.sizeOf(this).width >= MtLayout.desktopM;

  /// >= 1440 px: the 7/5 splits and three Servicios columns.
  bool get isDesktopWide => MediaQuery.sizeOf(this).width >= MtLayout.wide;
}
