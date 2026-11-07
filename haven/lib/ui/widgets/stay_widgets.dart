import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/app/settings.dart';
import 'package:haven/app/stay_store.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/models/stay_models.dart';
import 'package:haven/ui/stay/stay_view.dart';

class Photo extends StatelessWidget {
  const Photo({super.key, required this.id, this.radius = RadiusToken.r2xl, this.width = 900});

  static bool useCache = true;

  final String id;
  final RadiusToken radius;
  final int width;

  @override
  Widget build(BuildContext context) {
    return AppImage(
      src: HavenData.photo(id, width: width),
      radius: radius,
      useCache: useCache,
      width: double.infinity,
      height: double.infinity,
      placeholder: Skeleton(radius: radius, width: double.infinity, height: double.infinity),
      fallback: Surface(
        variant: SurfaceVariant.secondary,
        radius: radius,
        alignment: Alignment.center,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedImage01,
          size: 24,
          color: context.colors.muted,
        ),
      ),
    );
  }
}

class SaveHeart extends StatelessWidget {
  const SaveHeart({super.key, required this.stay});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: StayStore.instance,
      builder: (context, _) {
        final saved = StayStore.instance.isSaved(stay);
        return CircleButton(
          size: ButtonSize.sm,
          variant: ButtonVariant.secondary,
          semanticLabel: saved ? 'Remove from wishlist' : 'Save to wishlist',
          onPressed: () {
            StayStore.instance.toggleSaved(stay);
            ToastManager.show(
              context,
              title: Text(saved ? 'Removed from your wishlist' : 'Saved to your wishlist'),
            );
          },
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedFavourite,
            size: 16,
            color: saved ? colors.danger.base : colors.foreground,
          ),
        );
      },
    );
  }
}

class StayCard extends StatelessWidget {
  const StayCard({super.key, required this.stay, this.dates});

  final Stay stay;
  final DateTimeRange? dates;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(context.radii.r2xl),
              child: Carousel(
                itemCount: stay.photos.length,
                aspectRatio: 1,
                spacing: 0,
                showArrows: !context.isTouch,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => openStay(context, stay),
                  child: Photo(id: stay.photos[index], radius: RadiusToken.none, width: 700),
                ),
              ),
            ),
            if (stay.superhost)
              const Positioned(
                left: 10,
                top: 10,
                child: Chip(
                  size: SizeToken.sm,
                  variant: ChipVariant.secondary,
                  label: Text('Guest favourite'),
                ),
              ),
            Positioned(right: 8, top: 8, child: SaveHeart(stay: stay)),
          ],
        ),
        GestureDetector(
          onTap: () => openStay(context, stay),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Row(
                  spacing: 4,
                  children: [
                    Expanded(
                      child: JadeText(
                        stay.location,
                        style: context.text.sm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StarIcon(size: 12, color: colors.foreground),
                    JadeText(stay.rating.toStringAsFixed(2), style: context.text.sm),
                  ],
                ),
                JadeText(
                  stay.title,
                  style: context.text.sm.copyWith(color: colors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (dates case final dates?)
                  JadeText(
                    HavenData.range(dates),
                    style: context.text.sm.copyWith(color: colors.muted),
                  ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: HavenData.money(stay.nightly)),
                      TextSpan(
                        text: ' night',
                        style: TextStyle(color: colors.muted),
                      ),
                    ],
                  ),
                  style: context.text.sm,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StayGrid extends StatelessWidget {
  const StayGrid({super.key, required this.stays, this.dates});

  final List<Stay> stays;
  final DateTimeRange? dates;

  @override
  Widget build(BuildContext context) {
    return Grid(
      spacing: 20,
      runSpacing: 32,
      children: [
        for (final stay in stays)
          Col(
            span: 12,
            sm: 6,
            lg: 4,
            xl: 3,
            child: StayCard(stay: stay, dates: dates),
          ),
      ],
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return IconButton(
      variant: ButtonVariant.ghost,
      size: ButtonSize.sm,
      semanticLabel: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => Settings.instance.toggleBrightness(context.theme.brightness),
      icon: HugeIcon(icon: isDark ? HugeIcons.strokeRoundedSun03 : HugeIcons.strokeRoundedMoon02),
    );
  }
}
