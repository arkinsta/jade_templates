import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/app/stay_store.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/models/stay_models.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  StayCategory? _category;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: StayStore.instance,
      builder: (context, _) {
        final store = StayStore.instance;
        final stays = HavenData.stays.where((stay) {
          if (_category != null && stay.category != _category) return false;
          if (store.destination != HavenData.destinations.first &&
              !stay.location.contains(store.destination)) {
            return false;
          }
          return stay.guests >= store.guests;
        }).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SearchBar(),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 4,
                children: [
                  for (final category in [null, ...StayCategory.values])
                    _CategoryTab(
                      category: category,
                      isSelected: _category == category,
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (stays.isEmpty)
              EmptyState(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedSearch01,
                  size: 28,
                  color: colors.muted,
                ),
                title: const Text('No stays match your search'),
                description: const Text(
                  'Try fewer guests, another destination or a different category.',
                ),
                action: Button.secondary(
                  onPressed: () {
                    setState(() => _category = null);
                    store.search(
                      destination: HavenData.destinations.first,
                      dates: store.dates,
                      guests: 1,
                    );
                  },
                  child: const Text('Clear filters'),
                ),
              )
            else
              StayGrid(stays: stays, dates: store.dates),
          ],
        );
      },
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({required this.category, required this.isSelected, required this.onTap});

  final StayCategory? category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isSelected ? colors.foreground : colors.muted;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected ? colors.foreground : const Color(0x00000000),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                HugeIcon(
                  icon: category?.icon ?? HugeIcons.strokeRoundedHome01,
                  size: 22,
                  color: color,
                ),
                JadeText(
                  category?.label ?? 'All stays',
                  style: context.text.xs.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchBar extends StatelessWidget {
  const SearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = StayStore.instance;
    if (context.breakpoint.isMobile) {
      return GestureDetector(
        onTap: () => _openSheet(context),
        child: Surface(
          color: colors.surface,
          radius: RadiusToken.full,
          shadows: context.shadows.md,
          padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              const SearchIcon(size: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JadeText(
                      store.destination == HavenData.destinations.first
                          ? 'Where to?'
                          : store.destination,
                      style: context.text.sm,
                    ),
                    JadeText(
                      '${HavenData.range(store.dates)} · ${store.guests} ${store.guests == 1 ? 'guest' : 'guests'}',
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
              const HugeIcon(icon: HugeIcons.strokeRoundedFilterHorizontal, size: 18),
            ],
          ),
        ),
      );
    }
    return Surface(
      color: colors.surface,
      radius: RadiusToken.full,
      shadows: context.shadows.md,
      padding: const EdgeInsets.all(8),
      child: const _SearchFields(inline: true),
    );
  }

  void _openSheet(BuildContext context) {
    showBottomSheet<void>(
      context: context,
      builder: (sheet) =>
          const BottomSheet(title: Text('Find a stay'), body: _SearchFields(inline: false)),
    );
  }
}

class _SearchFields extends StatefulWidget {
  const _SearchFields({required this.inline});

  final bool inline;

  @override
  State<_SearchFields> createState() => _SearchFieldsState();
}

class _SearchFieldsState extends State<_SearchFields> {
  final _store = StayStore.instance;
  late String _destination = _store.destination;
  late DateTimeRange _dates = _store.dates;
  late int _guests = _store.guests;

  void _search() {
    _store.search(destination: _destination, dates: _dates, guests: _guests);
    if (!widget.inline) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      Select<String>(
        label: widget.inline ? null : const Text('Where'),
        variant: widget.inline ? FieldVariant.secondary : null,
        leading: const HugeIcon(icon: HugeIcons.strokeRoundedLocation01, size: 16),
        value: _destination,
        items: [for (final place in HavenData.destinations) SelectItem(value: place, label: place)],
        onChanged: (value) => setState(() => _destination = value ?? _destination),
      ),
      DateRangePicker(
        label: widget.inline ? null : const Text('When'),
        variant: widget.inline ? FieldVariant.secondary : null,
        value: _dates,
        minValue: HavenData.today,
        onChanged: (value) {
          if (value != null) setState(() => _dates = value);
        },
      ),
      NumberField(
        label: widget.inline ? null : const Text('Guests'),
        variant: widget.inline ? NumberFieldVariant.secondary : null,
        value: _guests,
        minValue: 1,
        maxValue: 12,
        onChanged: (value) => setState(() => _guests = value.toInt()),
      ),
    ];
    if (!widget.inline) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          ...fields,
          const SizedBox(height: 4),
          Button.primary(
            size: ButtonSize.lg,
            fullWidth: true,
            onPressed: _search,
            leading: const SearchIcon(),
            child: const Text('Search'),
          ),
        ],
      );
    }
    return Row(
      spacing: 8,
      children: [
        Expanded(flex: 3, child: fields[0]),
        Expanded(flex: 4, child: fields[1]),
        SizedBox(width: 150, child: fields[2]),
        Button.primary(
          onPressed: _search,
          leading: const SearchIcon(),
          child: const Text('Search'),
        ),
      ],
    );
  }
}
