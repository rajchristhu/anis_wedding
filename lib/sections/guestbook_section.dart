import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../services/links.dart';
import '../services/wish_store.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import '../widgets/reveal.dart';

/// RSVP form and guestbook of wishes.
class GuestbookSection extends StatefulWidget {
  /// Creates the section.
  const GuestbookSection({super.key});

  @override
  State<GuestbookSection> createState() => _GuestbookSectionState();
}

class _GuestbookSectionState extends State<GuestbookSection>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _message = TextEditingController();
  final _store = WishStore();
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _attending = true;
  int _guests = 1;
  bool _saving = false;
  Wish? _justSent;
  List<Wish> _wishes = [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final wishes = await _store.load();
    if (mounted) {
      setState(() => _wishes = wishes);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _message.dispose();
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    final wish = Wish(
      name: _name.text.trim(),
      message: _message.text.trim(),
      attending: _attending,
      guests: _attending ? _guests : 0,
      createdAtUtc: DateTime.now().toUtc(),
    );
    final wishes = await _store.add(wish);
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _wishes = wishes;
      _justSent = wish;
    });
    _name.clear();
    _message.clear();
    _confetti.forward(from: 0);
  }

  String _whatsAppText(Wish wish) {
    final rsvp = wish.attending
        ? 'I joyfully accept your invitation (${wish.guests} ${wish.guests == 1 ? 'guest' : 'guests'}).'
        : 'I regretfully cannot attend, but I am with you in spirit.';
    return 'Dear ${Wedding.groomShort} & ${Wedding.brideShort},\n\n$rsvp\n\n'
        '"${wish.message}"\n\n- ${wish.name}';
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyles.body.copyWith(
      color: Palette.champagne.withValues(alpha: 0.5),
      fontSize: 17,
    ),
    filled: true,
    fillColor: Palette.night.withValues(alpha: 0.5),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: Palette.gold.withValues(alpha: 0.6)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Palette.gold, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Palette.blush),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Palette.blush, width: 1.6),
    ),
    errorStyle: TextStyles.body.copyWith(color: Palette.blush, fontSize: 14),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 18),
      child: Column(
        children: [
          const SectionHeader(
            title: 'RSVP & Guestbook',
            kicker: 'Kindly respond',
          ),
          const SizedBox(height: 26),
          Reveal(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                OrnateCard(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    child: _justSent == null
                        ? _buildForm()
                        : _buildThanks(_justSent!),
                  ),
                ),
                Positioned.fill(
                  child: ConfettiBurst(progress: _confetti, seed: 99),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (_wishes.isEmpty)
            Text(
              'No wishes yet. Be the first!',
              style: TextStyles.body.copyWith(fontStyle: FontStyle.italic),
            )
          else
            for (final (i, w) in _wishes.take(12).indexed)
              Reveal(
                key: ValueKey(w.createdAtUtc),
                delay: Duration(milliseconds: 80 * (i % 4)),
                child: _WishCard(wish: w),
              ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Will you join us?',
            textAlign: TextAlign.center,
            style: TextStyles.body.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              _ChoicePill(
                label: 'Joyfully accept',
                icon: Icons.favorite,
                selected: _attending,
                onTap: () => setState(() => _attending = true),
              ),
              _ChoicePill(
                label: 'Regretfully decline',
                icon: Icons.heart_broken_outlined,
                selected: !_attending,
                onTap: () => setState(() => _attending = false),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _attending
                ? Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'GUESTS',
                          style: TextStyles.caps.copyWith(fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        _RoundIcon(
                          icon: Icons.remove,
                          label: 'Fewer guests',
                          onTap: _guests > 1
                              ? () => setState(() => _guests--)
                              : null,
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '$_guests',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: Fonts.caps,
                              fontSize: 24,
                              color: Palette.gold,
                            ),
                          ),
                        ),
                        _RoundIcon(
                          icon: Icons.add,
                          label: 'More guests',
                          onTap: _guests < 10
                              ? () => setState(() => _guests++)
                              : null,
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            style: TextStyles.body,
            cursorColor: Palette.gold,
            decoration: _decoration('Your name *'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please tell us your name'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _message,
            minLines: 3,
            maxLines: 5,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyles.body,
            cursorColor: Palette.gold,
            decoration: _decoration('Your wishes for the couple *').copyWith(
              counterStyle: TextStyles.body.copyWith(
                fontSize: 12,
                color: Palette.champagne,
              ),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please write a few words of blessing'
                : null,
          ),
          const SizedBox(height: 16),
          Center(
            child: GoldButton(
              label: _saving ? 'Sending…' : 'Send wishes',
              icon: Icons.send,
              onPressed: _saving ? null : () => unawaited(_submit()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThanks(Wish wish) {
    return Column(
      children: [
        const Icon(Icons.favorite, color: Palette.rose, size: 46),
        const SizedBox(height: 10),
        Text(
          'Thank you, ${wish.name}!',
          textAlign: TextAlign.center,
          style: TextStyles.script.copyWith(fontSize: 38, color: Palette.ivory),
        ),
        const SizedBox(height: 8),
        Text(
          wish.attending
              ? 'We can’t wait to celebrate with you.'
              : 'You will be dearly missed. Thank you for your blessings.',
          textAlign: TextAlign.center,
          style: TextStyles.body,
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            GoldButton(
              label: 'Send on WhatsApp',
              icon: Icons.chat,
              onPressed: () =>
                  unawaited(Links.open(Links.whatsApp(_whatsAppText(wish)))),
            ),
            GoldButton(
              label: 'Write another',
              icon: Icons.edit,
              outlined: true,
              onPressed: () => setState(() => _justSent = null),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: selected ? Palette.goldFoil : null,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Palette.gold),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle : icon,
                  size: 18,
                  color: selected ? Palette.maroon : Palette.gold,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyles.body.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: selected ? Palette.maroon : Palette.ivory,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      enabled: onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Palette.gold.withValues(alpha: onTap == null ? 0.3 : 1),
            ),
          ),
          child: Icon(
            icon,
            color: Palette.gold.withValues(alpha: onTap == null ? 0.3 : 1),
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _WishCard extends StatelessWidget {
  const _WishCard({required this.wish});

  final Wish wish;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.night.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: wish.attending ? Palette.gold : Palette.blush,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '“${wish.message}”',
            style: TextStyles.body.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                wish.attending ? Icons.favorite : Icons.favorite_border,
                size: 14,
                color: Palette.rose,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  wish.attending
                      ? '${wish.name} · attending (${wish.guests})'
                      : '${wish.name} · sending love',
                  style: TextStyles.caps.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
