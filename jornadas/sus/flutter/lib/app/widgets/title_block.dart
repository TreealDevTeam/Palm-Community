import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';

class TitleBlock extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    this.titleStyle = AppTextStyles.heading,
    super.key,
  });

  final String title;
  final String subtitle;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      Text(title, textAlign: TextAlign.center, style: titleStyle),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: AppTextStyles.subtitle,
      ),
    ],
  );
}
