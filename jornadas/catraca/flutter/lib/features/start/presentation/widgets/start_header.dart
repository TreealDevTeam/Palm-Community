import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/widgets/treeal_logo.dart';
import 'package:palm_treeal_sdk/l10n/generated/app_localizations.dart';

class StartHeader extends StatelessWidget {
  const new({this.onSettings, super.key});

  static const _iconSize = 48.0;

  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: _iconSize),
      const Expanded(child: Center(child: TreealLogo())),
      IconButton(
        onPressed: onSettings,
        tooltip: AppLocalizations.of(context).startSettings,
        padding: EdgeInsets.zero,
        iconSize: _iconSize,
        constraints: const BoxConstraints.tightFor(
          width: _iconSize,
          height: _iconSize,
        ),
        icon: SvgPicture.asset(AppAssets.iconSettings),
      ),
    ],
  );
}
