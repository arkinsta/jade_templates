import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/app/stay_store.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/models/stay_models.dart';
import 'package:haven/ui/stay/stay_view.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

class TripsContents extends StatelessWidget {
  const TripsContents({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: StayStore.instance,
      builder: (context, _) {
        final trips = StayStore.instance.trips;
        if (trips.isEmpty) {
          return EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedLuggage01,
              size: 32,
              color: colors.muted,
            ),
            title: const Text('No trips booked yet'),
            description: const Text('When you book a stay it will show up here.'),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [for (final trip in trips) _TripCard(trip: trip)],
        );
      },
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final days = trip.dates.start.difference(HavenData.today).inDays;
    return Card(
      padding: const EdgeInsets.all(10),
      isPressable: true,
      onPressed: () => openStay(context, trip.stay),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(
            width: 108,
            height: 108,
            child: Photo(id: trip.stay.photos.first, radius: RadiusToken.xl, width: 300),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Chip(
                  size: SizeToken.sm,
                  color: ColorRoleToken.accent,
                  label: Text(days <= 0 ? 'Happening now' : 'In $days days'),
                ),
                JadeText(trip.stay.location, style: context.text.base),
                JadeText(
                  '${HavenData.range(trip.dates)} · ${trip.nights} nights · ${trip.guests} ${trip.guests == 1 ? 'guest' : 'guests'}',
                  style: context.text.sm.copyWith(color: colors.muted),
                ),
                JadeText(
                  'Hosted by ${trip.stay.host}',
                  style: context.text.sm.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          Dropdown(
            placement: PlacementToken.bottomRight,
            trigger: IconButton(
              variant: ButtonVariant.ghost,
              size: ButtonSize.sm,
              semanticLabel: 'Trip options',
              onPressed: null,
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoreVertical),
            ),
            items: [
              DropdownItem(
                label: const Text('Message host'),
                onTap: () =>
                    ToastManager.show(context, title: Text('Message sent to ${trip.stay.host}')),
              ),
              DropdownItem(
                label: const Text('Get directions'),
                onTap: () => ToastManager.show(context, title: const Text('Directions opened')),
              ),
              const DropdownSeparator(),
              DropdownItem(
                label: const Text('Cancel trip'),
                variant: DropdownItemVariant.danger,
                onTap: () => _cancel(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => Dialog(
        status: DialogStatus.danger,
        icon: const HugeIcon(icon: HugeIcons.strokeRoundedCalendarRemove01),
        title: const Text('Cancel this trip?'),
        body: Text('You’ll get a full refund for ${trip.stay.location}.'),
        footer: DialogActions(
          children: [
            Button.ghost(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Keep trip'),
            ),
            Button.danger(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Cancel trip'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    StayStore.instance.cancel(trip);
    ToastManager.show(context, title: const Text('Trip cancelled'));
  }
}

class WishlistContents extends StatelessWidget {
  const WishlistContents({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: StayStore.instance,
      builder: (context, _) {
        final saved = StayStore.instance.saved;
        if (saved.isEmpty) {
          return EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedFavourite,
              size: 32,
              color: colors.muted,
            ),
            title: const Text('Your wishlist is empty'),
            description: const Text('Tap the heart on a stay to save it for later.'),
          );
        }
        return StayGrid(stays: saved);
      },
    );
  }
}
