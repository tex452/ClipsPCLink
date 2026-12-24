import 'package:flutter/material.dart';

import '../../common.dart';

/// Clip's computers, reached straight through Tailscale.
/// An empty address hides that computer until it is filled in.
const List<MapEntry<String, String>> kClipsPCs = [
  MapEntry('Alienware', '100.84.242.22'),
  MapEntry('i9', '100.106.194.70'),
];

Widget buildClipsPCList(BuildContext context) {
  final pcs = kClipsPCs.where((pc) => pc.value.isNotEmpty).toList();
  if (pcs.isEmpty) return const SizedBox.shrink();
  final buttonStyle = ElevatedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 16),
  );
  return Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Column(
      children: [
        for (final pc in pcs)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton.icon(
                      style: buttonStyle,
                      icon: const Icon(Icons.computer),
                      label:
                          Text(pc.key, style: const TextStyle(fontSize: 18)),
                      onPressed: () => connect(context, pc.value),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton.icon(
                      style: buttonStyle,
                      icon: const Icon(Icons.folder),
                      label: const Text('Files',
                          style: TextStyle(fontSize: 18)),
                      onPressed: () =>
                          connect(context, pc.value, isFileTransfer: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
