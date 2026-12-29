import 'package:material_ui/material_ui.dart';

class DesignPanel extends StatelessWidget {
  const DesignPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xffddd5c4)),
      borderRadius: BorderRadius.circular(18),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

class DesignSectionHeading extends StatelessWidget {
  const DesignSectionHeading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Instrument Serif',
        fontSize: 32,
        height: 1.1,
      ),
    ),
  );
}

class DesignMarker extends StatelessWidget {
  const DesignMarker(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 22, height: 2, color: const Color(0xffd0101a)),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xff0b4892),
            letterSpacing: 1.2,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class CheckInChoice extends StatelessWidget {
  const CheckInChoice({
    super.key,
    required this.title,
    required this.detail,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xff757d92)),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        color: onPressed == null ? const Color(0xffece8de) : Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          mouseCursor: onPressed == null
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          focusColor: const Color(0xffd9efff),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: background,
                    foregroundColor: foreground,
                    child: Icon(icon),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          detail,
                          style: const TextStyle(color: Color(0xff4f5a70)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xff06142e),
                    foregroundColor: Colors.white,
                    child: Icon(Icons.chevron_right, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DesignPair extends StatelessWidget {
  const DesignPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final paired =
          constraints.maxWidth >= 696 &&
          MediaQuery.textScalerOf(context).scale(16) < 23;
      return paired
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: first),
                const SizedBox(width: 20),
                Expanded(child: second),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [first, const SizedBox(height: 20), second],
            );
    },
  );
}

class ServiceWelcome extends StatelessWidget {
  const ServiceWelcome({
    super.key,
    required this.serviceName,
    required this.churchName,
    required this.serviceTime,
    required this.campusName,
    required this.onQr,
    required this.onVolunteer,
    this.registrationAction,
  });

  final String serviceName;
  final String churchName;
  final String serviceTime;
  final String campusName;
  final VoidCallback? onQr;
  final VoidCallback? onVolunteer;
  final Widget? registrationAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DesignPair(
        first: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DesignMarker(serviceName),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Welcome to '),
                    TextSpan(
                      text: churchName,
                      style: const TextStyle(color: Color(0xff0b4892)),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontFamily: 'Instrument Serif',
                  fontSize: 48,
                  height: 1.05,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: Color(0xffe8961e), width: 3),
                ),
              ),
              padding: const EdgeInsets.only(left: 12),
              child: Text('$serviceTime\n$campusName'),
            ),
          ],
        ),
        second: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffe8961e)),
              borderRadius: BorderRadius.circular(26),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Image.asset(
                'assets/design/welcome-scene.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 26),
      const DesignSectionHeading('How would you like to check in?'),
      const SizedBox(height: 12),
      DesignPair(
        first: CheckInChoice(
          title: 'Scan QR code',
          detail: 'Use a card or phone',
          icon: Icons.qr_code_scanner,
          background: const Color(0xffd9efff),
          foreground: const Color(0xff0b4892),
          onPressed: onQr,
        ),
        second: CheckInChoice(
          title: 'Ask a volunteer',
          detail: 'Check in by name',
          icon: Icons.people_outline,
          background: const Color(0xfffff0d7),
          foreground: const Color(0xff704206),
          onPressed: onVolunteer,
        ),
      ),
      const SizedBox(height: 16),
      if (registrationAction != null) ...[
        Align(alignment: Alignment.centerLeft, child: registrationAction),
        const SizedBox(height: 12),
      ],
      const Text('You’re welcome to attend without checking in.'),
    ],
  );
}
