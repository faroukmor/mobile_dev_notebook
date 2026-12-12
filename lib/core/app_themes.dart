import 'package:flutter/material.dart';

// ───────── The 4 themes ─────────

class AppBg {
  final String id; // also the name key in the translations below
  final Color top;
  final Color bottom;
  final Color seed; // main color of buttons, etc.
  final bool dark;
  final String? image; // picture file in assets/bg (null = plain color)

  const AppBg(this.id, this.top, this.bottom, this.seed,
      {this.dark = false, this.image});
}

const kDefault =
    AppBg('default', Color(0xFFFFFFFF), Color(0xFFF2F2F7), Color(0xFF5C6BC0));
const kDark = AppBg('dark', Color(0xFF1C1C1E), Color(0xFF000000), Color(0xFF7C8CF0),
    dark: true);
// Pictures: files inside the assets/bg folder. To use another one, replace the file.
const kSunset = AppBg('sunset', Color(0xFF2A1B54), Color(0xFFD9735F), Color(0xFFFF8A65),
    dark: true, image: 'assets/bg/sunset.jpg');
const kSky = AppBg('sky', Color(0xFFAAD2FA), Color(0xFFFFECE1), Color(0xFF4A8FE0),
    image: 'assets/bg/sky.jpg');

const List<AppBg> kThemes = [kDefault, kDark, kSunset, kSky];
