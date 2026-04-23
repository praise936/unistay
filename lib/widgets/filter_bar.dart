import 'package:flutter/material.dart';

class FilterBar extends StatefulWidget {
  final Function(Map<String,dynamic>) onFilter;
  const FilterBar({super.key, required this.onFilter});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  String? _type;
  final _types = ['bedsitter','single','double','studio'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        const Text('Filter: ', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        ..._types.map((t) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text(t),
            selected: _type == t,
            onSelected: (sel) {
              setState(() => _type = sel ? t : null);
              widget.onFilter({'house_type': sel ? t : ''});
            },
          ),
        )),
      ]),
    );
  }
}
