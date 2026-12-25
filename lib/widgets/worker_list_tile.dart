import 'package:flutter/material.dart';

import '../models/worker.dart';

class WorkerListTile extends StatelessWidget {
  const WorkerListTile({
    super.key,
    required this.worker,
    required this.onTap,
    this.showCity = false,
  });

  final Worker worker;
  final VoidCallback onTap;
  final bool showCity;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = worker.avatarUrl?.trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
    final details = showCity
        ? '${worker.city} • ${worker.experienceYears} سال سابقه'
        : '${worker.experienceYears} سال سابقه';

    return Card(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundImage: hasAvatar ? NetworkImage(avatarUrl!) : null,
            child: hasAvatar ? null : const Icon(Icons.engineering),
          ),
          title: Text(
            worker.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('${worker.headline}\n$details'),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_left),
        ),
      ),
    );
  }
}
