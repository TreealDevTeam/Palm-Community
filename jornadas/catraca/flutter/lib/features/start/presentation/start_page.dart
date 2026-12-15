import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/widgets/app_page.dart';
import 'package:palm_treeal_sdk/app/widgets/fade_in.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_scanner_hand.dart';
import 'package:palm_treeal_sdk/app/widgets/slide_in.dart';
import 'package:palm_treeal_sdk/features/start/presentation/widgets/start_actions.dart';
import 'package:palm_treeal_sdk/features/start/presentation/widgets/start_header.dart';

class StartPage extends StatelessWidget {
  const new({this.onScanPalm, this.onNewRecord, this.onSettings, super.key});

  final VoidCallback? onScanPalm;
  final VoidCallback? onNewRecord;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) => AppPage(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(40, 72, 40, 57),
      child: Column(
        children: [
          SlideIn(fromY: -120, child: StartHeader(onSettings: onSettings)),
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 32),
                child: FadeIn(
                  opacity: 0.3,
                  duration: Duration(milliseconds: 1200),
                  child: PalmScannerHand(),
                ),
              ),
            ),
          ),
          SlideIn(
            fromY: 366,
            curve: Curves.linear,
            child: StartActions(
              onScanPalm: onScanPalm,
              onNewRecord: onNewRecord,
            ),
          ),
        ],
      ),
    ),
  );
}
