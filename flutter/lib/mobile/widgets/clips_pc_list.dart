import 'package:flutter/material.dart';

import '../../common.dart';

/// Clip's computers, reached straight through Tailscale.
/// An empty address hides that button until it is filled in.
const List<MapEntry<String, String>> kClipsPCs = [
  MapEntry('Alienware', '100.84.242.22'),
  MapEntry('i9', ''),
];

Widget buildClipsPCList(BuildContext context) {
  final pcs = kClipsPCs.where((pc) => pc.value.isNotEmpty).toList();
  if (pcs.isEmpty) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Row(
      children: [
        for (final pc in pcs)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: const Icon(Icons.computer),
                label: Text(pc.key, style: const TextStyle(fontSize: 18)),
                onPressed: () => connect(context, pc.value),
              ),
            ),
          ),
      ],
    ),
  );
}
