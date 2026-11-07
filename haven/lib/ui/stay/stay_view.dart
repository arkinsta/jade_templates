import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/app/stay_store.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/models/stay_models.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

Future<void> openStay(BuildContext context, Stay stay) {
  return push<void>(
    context: context,
    rootNavigator: true,
    builder: (_) => StayView(stay: stay),
  );
}

class StayView extends StatelessWidget {
  const StayView({super.key, required this.stay});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final wide = context.screenWidth >= 1000;

    final photos = isMobile
        ? ClipRRect(
            borderRadius: BorderRadius.circular(context.radii.r2xl),
            child: Carousel(
              itemCount: stay.photos.length,
              aspectRatio: 4 / 3,
              spacing: 0,
              showArrows: false,
              itemBuilder: (context, index) =>
                  Photo(id: stay.photos[index], radius: RadiusToken.none, width: 900),
            ),
          )
        : SizedBox(
            height: 420,
            child: Row(
              spacing: 8,
              children: [
                Expanded(flex: 2, child: Photo(id: stay.photos[0], width: 1400)),
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      Expanded(child: Photo(id: stay.photos[1], width: 700)),
                      Expanded(child: Photo(id: stay.photos[2], width: 700)),
                    ],
                  ),
                ),
              ],
            ),
          );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            JadeText('Entire home in ${stay.location}', style: context.text.lg),
            JadeText(
              '${stay.guests} guests · ${stay.bedrooms} ${stay.bedrooms == 1 ? 'bedroom' : 'bedrooms'} · '
              '${stay.baths} ${stay.baths == 1 ? 'bath' : 'baths'}',
              style: context.text.sm.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 4),
            Row(
              spacing: 6,
              children: [
                StarIcon(size: 14, color: colors.foreground),
                JadeText(
                  '${stay.rating.toStringAsFixed(2)} · ${stay.reviews} reviews',
                  style: context.text.sm,
                ),
              ],
            ),
          ],
        ),
        const Separator(),
        User(
          avatarName: stay.host,
          name: Text('Hosted by ${stay.host}'),
          description: Text(stay.superhost ? 'Superhost · 6 years hosting' : '3 years hosting'),
        ),
        const Separator(),
        Column(
          spacing: 16,
          children: [
            for (final (icon, title, detail) in [
              (
                HugeIcons.strokeRoundedKey01,
                'Self check-in',
                'Check yourself in with the smart lock.',
              ),
              (
                HugeIcons.strokeRoundedLocation01,
                'Great location',
                'Guests rated the location 5 stars.',
              ),
              (
                HugeIcons.strokeRoundedCalendar03,
                'Free cancellation',
                'Cancel up to 5 days before check-in.',
              ),
            ])
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  HugeIcon(icon: icon, size: 22, color: colors.foreground),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JadeText(title, style: context.text.sm),
                        JadeText(detail, style: context.text.sm.copyWith(color: colors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
        const Separator(),
        JadeText(stay.description, style: context.text.base.copyWith(height: 1.6)),
        const Separator(),
        JadeText('What this place offers', style: context.text.lg),
        Grid(
          spacing: 12,
          runSpacing: 14,
          children: [
            for (final amenity in stay.amenities)
              Col(
                span: 6,
                child: Row(
                  spacing: 12,
                  children: [
                    HugeIcon(icon: amenity.icon, size: 20, color: colors.foreground),
                    Expanded(child: JadeText(amenity.label, style: context.text.sm)),
                  ],
                ),
              ),
          ],
        ),
        const Separator(),
        Row(
          spacing: 8,
          children: [
            StarIcon(size: 18, color: colors.foreground),
            JadeText(
              '${stay.rating.toStringAsFixed(2)} · ${stay.reviews} reviews',
              style: context.text.lg,
            ),
          ],
        ),
        Grid(
          spacing: 24,
          runSpacing: 20,
          children: [
            for (final (name, date, body) in HavenData.reviews)
              Col(
                span: 12,
                md: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    User(avatarName: name, name: Text(name), description: Text(date)),
                    JadeText(body, style: context.text.sm),
                  ],
                ),
              ),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            variant: ButtonVariant.ghost,
            size: ButtonSize.sm,
            semanticLabel: 'Share',
            onPressed: () => ToastManager.show(context, title: const Text('Link copied')),
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedShare08),
          ),
          SaveHeart(stay: stay),
        ],
      ),
      maxBodyWidth: 1160,
      bottomBar: wide ? null : _MobileReserveBar(stay: stay),
      scrollBody: ScrollBody(
        padding: EdgeInsets.fromLTRB(isMobile ? 16 : 32, 0, isMobile ? 16 : 32, 48),
        children: [
          JadeText(stay.title, style: isMobile ? context.text.h5 : context.text.h4),
          const SizedBox(height: 16),
          photos,
          const SizedBox(height: 28),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 56,
              children: [
                Expanded(flex: 3, child: details),
                Expanded(flex: 2, child: BookingCard(stay: stay)),
              ],
            )
          else
            details,
        ],
      ),
    );
  }
}

class _MobileReserveBar extends StatelessWidget {
  const _MobileReserveBar({required this.stay});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = StayStore.instance;
    return Surface(
      color: colors.surface,
      shadows: context.shadows.lg,
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + context.bottomPadding),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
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
                  style: context.text.base,
                ),
                JadeText(
                  HavenData.range(store.dates),
                  style: context.text.xs.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          Button.primary(
            size: ButtonSize.lg,
            onPressed: () => showBottomSheet<void>(
              context: context,
              builder: (sheet) => BottomSheet(
                body: SingleChildScrollView(child: BookingCard(stay: stay, bare: true)),
              ),
            ),
            child: const Text('Reserve'),
          ),
        ],
      ),
    );
  }
}

class BookingCard extends StatefulWidget {
  const BookingCard({super.key, required this.stay, this.bare = false});

  final Stay stay;
  final bool bare;

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  late DateTimeRange _dates = StayStore.instance.dates;
  late int _guests = StayStore.instance.guests.clamp(1, widget.stay.guests);

  Future<void> _reserve() async {
    final nights = _dates.end.difference(_dates.start).inDays;
    final total = _total(nights);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => Dialog(
        icon: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03),
        status: DialogStatus.accent,
        title: const Text('Confirm your stay'),
        body: Text(
          '${widget.stay.title}\n${HavenData.range(_dates)} · $nights nights · $_guests '
          '${_guests == 1 ? 'guest' : 'guests'}\nTotal ${HavenData.money(total)}',
        ),
        footer: DialogActions(
          children: [
            Button.ghost(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Not yet'),
            ),
            Button.primary(onPressed: () => Navigator.pop(dialog, true), child: const Text('Book')),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    StayStore.instance.book(widget.stay, _dates, _guests);
    if (widget.bare) Navigator.pop(context);
    ToastManager.show(
      context,
      title: const Text('You’re going!'),
      description: Text(
        '${widget.stay.location} · ${HavenData.range(_dates)}. Find it under Trips.',
      ),
      color: ColorRoleToken.success,
    );
  }

  double _total(int nights) {
    final base = widget.stay.nightly * nights;
    return base + 85 + base * 0.12;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final nights = _dates.end.difference(_dates.start).inDays;
    final base = widget.stay.nightly * nights;
    final rows = [
      ('${HavenData.money(widget.stay.nightly)} × $nights nights', base),
      ('Cleaning fee', 85.0),
      ('Service fee', base * 0.12),
    ];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: HavenData.money(widget.stay.nightly)),
              TextSpan(
                text: ' night',
                style: TextStyle(color: colors.muted),
              ),
            ],
          ),
          style: context.text.h5,
        ),
        DateRangePicker(
          label: const Text('Dates'),
          value: _dates,
          minValue: HavenData.today,
          onChanged: (value) {
            if (value != null && value.end.isAfter(value.start)) setState(() => _dates = value);
          },
        ),
        NumberField(
          label: Text('Guests · up to ${widget.stay.guests}'),
          value: _guests,
          minValue: 1,
          maxValue: widget.stay.guests,
          onChanged: (value) => setState(() => _guests = value.toInt()),
        ),
        Button.primary(
          size: ButtonSize.lg,
          fullWidth: true,
          onPressed: _reserve,
          child: const Text('Reserve'),
        ),
        JadeText(
          'You won’t be charged yet',
          style: context.text.xs.copyWith(color: colors.muted),
          textAlign: TextAlign.center,
        ),
        for (final (label, value) in rows)
          Row(
            children: [
              Expanded(
                child: JadeText(label, style: context.text.sm.copyWith(color: colors.muted)),
              ),
              JadeText(HavenData.money(value), style: context.text.sm, tabularFigures: true),
            ],
          ),
        const Separator(),
        Row(
          children: [
            Expanded(child: JadeText('Total', style: context.text.base)),
            JadeText(
              HavenData.money(_total(nights)),
              style: context.text.base,
              tabularFigures: true,
            ),
          ],
        ),
      ],
    );
    if (widget.bare) return content;
    return Surface(
      color: colors.surface,
      radius: RadiusToken.r3xl,
      shadows: context.shadows.lg,
      padding: const EdgeInsets.all(22),
      child: content,
    );
  }
}
