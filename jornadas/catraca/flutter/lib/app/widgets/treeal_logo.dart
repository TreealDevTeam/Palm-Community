import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';

class TreealLogo extends StatelessWidget {
  const new({super.key, this.width = 172});

  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    AppAssets.logoTreealWhite,
    width: width,
    cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
    filterQuality: FilterQuality.high,
    semanticLabel: 'Treeal',
  );
}
