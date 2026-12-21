import 'package:flutter/material.dart';

/// Golden baselines are made on Linux, where CI runs the suite: Flutter draws
/// text slightly differently on each platform, so a baseline from macOS fails
/// there. See "Golden tests are Linux baselines" in the README.
///
/// Every golden test file starts with `@Tags(['golden'])`, so a Mac can run
/// the rest with `fvm flutter test --exclude-tags golden`.

/// The baseline of [name] in [brightness]: `goldens/<name>_<light|dark>.png`,
/// next to the test.
String goldenFile(String name, Brightness brightness) =>
    'goldens/${name}_${brightness.name}.png';
