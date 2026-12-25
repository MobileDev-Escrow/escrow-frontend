import 'package:flutter/material.dart';

import 'theme.dart';

/// Charcoal full-width CTA — the dark block with white label in every frame.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled && onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: active ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor:
              active ? AppColors.ink : AppColors.chipLight,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.chipLight,
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Grey pill button used next to the charcoal one on list headers.
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool dark;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: dark ? AppColors.ink : AppColors.fill,
          foregroundColor: dark ? Colors.white : AppColors.inkSoft,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Small grey text link under a CTA ("Forgot password", "Cancel", "Resend").
class GhostLink extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const GhostLink(this.label, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.placeholder,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Trailing chevron row — the back arrow at the top of pushed screens.
class BackBar extends StatelessWidget {
  final String? title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  const BackBar({super.key, this.title, this.onBack, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 20, color: AppColors.ink),
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          if (title != null)
            Expanded(
              child: Text(
                title!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ...actions,
        ],
      ),
    );
  }
}

/// Status pill — chip in the top-right of list cards. Tone follows status.
class StatusChip extends StatelessWidget {
  final String label;
  final StatusTone tone;

  const StatusChip(this.label, {super.key, this.tone = StatusTone.dark});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusTone.dark => (AppColors.chipDark, Colors.white),
      StatusTone.mid => (AppColors.chipMid, Colors.white),
      StatusTone.light => (AppColors.chipLight, Colors.white),
      StatusTone.outline => (Colors.white, AppColors.inkSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: tone == StatusTone.outline
            ? Border.all(color: AppColors.chipLight)
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

enum StatusTone { dark, mid, light, outline }

/// The five-step escrow spine: Created → Paid → Shipped → Inspecting → Released.
/// Lives in a light-grey band, active dot charcoal, pending dots pale.
class StepRail extends StatelessWidget {
  final int activeStep;
  final List<String> labels;

  static const defaultLabels = [
    'Created',
    'Paid',
    'Shipped',
    'Inspecting',
    'Released',
  ];

  const StepRail({
    super.key,
    required this.activeStep,
    this.labels = defaultLabels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.fill,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    key: ValueKey('step-$i'),
                    width: 18,
                    height: 14,
                    color:
                        i < activeStep ? AppColors.ink : AppColors.chipLight,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: i < activeStep
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: i < activeStep
                          ? AppColors.ink
                          : AppColors.placeholder,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Flat grey info card — heading plus body lines on every detail screen.
class InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const InfoCard({
    super.key,
    required this.title,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// One grey line of secondary text inside an InfoCard.
class InfoLine extends StatelessWidget {
  final String text;
  final bool strong;

  const InfoLine(this.text, {super.key, this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: strong ? 15 : 13,
          height: 1.45,
          fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
          color: strong ? AppColors.ink : AppColors.inkSoft,
        ),
      ),
    );
  }
}

/// Grey rounded image slot with the mountain glyph — thumbnails and uploads.
class ImageSlot extends StatelessWidget {
  final double size;
  final String url;
  final VoidCallback? onTap;
  final String overlayLabel;

  const ImageSlot({
    super.key,
    this.size = 56,
    this.url = '',
    this.onTap,
    this.overlayLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = url.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: size,
          height: size,
          color: AppColors.fill,
          child: hasImage
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const _SlotGlyph(),
                )
              : const _SlotGlyph(),
        ),
      ),
    );
  }
}

class _SlotGlyph extends StatelessWidget {
  const _SlotGlyph();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.image_outlined, size: 26, color: AppColors.chipMid),
    );
  }
}

/// Dashed upload target used on shipping-proof / parcel-proof screens.
class UploadSlot extends StatelessWidget {
  final bool attached;
  final String imageUrl;
  final VoidCallback onAttach;
  final VoidCallback? onRemove;
  final String hint;

  const UploadSlot({
    super.key,
    required this.attached,
    required this.imageUrl,
    required this.onAttach,
    this.onRemove,
    this.hint = 'Tap to attach a photo',
  });

  @override
  Widget build(BuildContext context) {
    if (attached) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Container(
              height: 150,
              width: double.infinity,
              color: AppColors.fill,
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.image_outlined)))
                  : const Center(
                      child: Icon(Icons.image_outlined,
                          size: 40, color: AppColors.chipMid)),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close,
                      size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      );
    }

    return GestureDetector(
      onTap: onAttach,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.chipLight, width: 1.4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_outlined,
                size: 30, color: AppColors.chipMid),
            const SizedBox(height: 10),
            Text(
              hint,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.placeholder),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two pill tabs on the list screens (Buying / Selling).
class TabPills extends StatelessWidget {
  final int active;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  const TabPills({
    super.key,
    required this.active,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SecondaryButton(
              label: labels[i],
              dark: i == active,
              onPressed: () => onChanged(i),
            ),
          ),
      ],
    );
  }
}

/// Circular avatar in list headers; falls back to a solid dot.
class AvatarDot extends StatelessWidget {
  final double size;
  final String url;
  final VoidCallback? onTap;

  const AvatarDot({super.key, this.size = 30, this.url = '', this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.ink,
        backgroundImage: url.isNotEmpty ? NetworkImage(url) : null,
      ),
    );
  }
}

/// Label + field pair on the create-record form.
class LabelledField extends StatelessWidget {
  final String label;
  final String hint;
  final int maxLines;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool enabled;

  const LabelledField({
    super.key,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.controller,
    this.keyboardType,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          minLines: maxLines > 1 ? maxLines : null,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
          ),
          style: const TextStyle(fontSize: 14, color: AppColors.ink),
        ),
      ],
    );
  }
}

/// Pinned footer: optional hairline note above the primary CTA.
class BottomActionBar extends StatelessWidget {
  final String? note;
  final Widget child;

  const BottomActionBar({super.key, this.note, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        note != null ? 10 : 16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (note != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                note!,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.placeholder),
              ),
            ),
            const SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }
}

/// Full-screen media viewer used for evidence (both roles).
class MediaViewer extends StatelessWidget {
  final String url;
  final String title;

  const MediaViewer({super.key, required this.url, this.title = 'Evidence'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 15)),
      ),
      body: Center(
        child: url.isEmpty
            ? const Icon(Icons.image_outlined,
                size: 64, color: Colors.white54)
            : InteractiveViewer(
                child: Image.network(
                  url,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      size: 64,
                      color: Colors.white54),
                ),
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.black,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ViewerAction(
                icon: Icons.download_outlined,
                label: 'Save',
                onTap: () {},
              ),
              _ViewerAction(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: () {},
              ),
              _ViewerAction(
                icon: Icons.close,
                label: 'Close',
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ViewerAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
