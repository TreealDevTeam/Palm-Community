import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/widgets/gov_scaffold.dart';

class GovServiceMenu extends StatelessWidget {
  const GovServiceMenu({
    required this.name,
    required this.onAppointment,
    required this.onMedications,
    required this.onExams,
    super.key,
  });

  final String name;
  final VoidCallback onAppointment;
  final VoidCallback onMedications;
  final VoidCallback onExams;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GovBluePanel(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ministério da Saúde',
              style: TextStyle(color: Color(0xFFD4E5FF), fontSize: 14),
            ),
            const Text(
              'Serviços do SUS',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Divider(color: Color(0x55FFFFFF), height: 28),
            const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFFAEF2D4),
                  size: 22,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Palma reconhecida',
                    style: TextStyle(
                      color: Color(0xFFAEF2D4),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(0, 10 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              ),
              child: Text(
                name,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'Escolha um serviço',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 10),
      _ServiceCard(
        title: 'Consulta médica',
        description: 'Confirme sua chegada para a consulta.',
        icon: Icons.medical_services_outlined,
        accent: AppColors.primary,
        iconBackground: const Color(0xFFDCEAFF),
        emphasized: true,
        onTap: onAppointment,
      ),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 10.0;
          final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final useColumns = constraints.maxWidth >= 302 && textScale <= 1.2;
          final medications = _ServiceCard(
            title: 'Retirada de medicamentos',
            description: 'Veja o que está disponível.',
            icon: Icons.medication_outlined,
            accent: const Color(0xFF116147),
            iconBackground: const Color(0xFFDDF4E9),
            horizontal: !useColumns,
            onTap: onMedications,
          );
          final exams = _ServiceCard(
            title: 'Agendamento de exames',
            description: 'Escolha a especialidade.',
            icon: Icons.calendar_month_outlined,
            accent: const Color(0xFF705203),
            iconBackground: const Color(0xFFFFF1C7),
            horizontal: !useColumns,
            onTap: onExams,
          );
          if (!useColumns) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                medications,
                const SizedBox(height: gap),
                exams,
              ],
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: medications),
                const SizedBox(width: gap),
                Expanded(child: exams),
              ],
            ),
          );
        },
      ),
    ],
  );
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.iconBackground,
    required this.onTap,
    this.horizontal = true,
    this.emphasized = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final Color iconBackground;
  final VoidCallback onTap;
  final bool horizontal;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final iconBadge = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: iconBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: accent, size: 23),
    );
    final arrow = Icon(Icons.arrow_forward, color: accent, size: 19);
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: emphasized ? 19 : 16,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 13,
            height: 1.3,
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      child: Material(
        color: emphasized ? const Color(0xFFEDF4FF) : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: emphasized ? const Color(0xFFB8D1F9) : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(emphasized ? 16 : 14),
            child: horizontal
                ? Row(
                    children: [
                      iconBadge,
                      const SizedBox(width: 12),
                      Expanded(child: copy),
                      const SizedBox(width: 8),
                      arrow,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [iconBadge, arrow],
                      ),
                      const SizedBox(height: 10),
                      copy,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
