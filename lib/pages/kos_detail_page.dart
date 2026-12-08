import 'package:flutter/material.dart';

class KosDetailPage extends StatelessWidget {
  const KosDetailPage({
    super.key,
    required this.kosId,
    this.name,
    this.address,
    this.price,
  });

  final String kosId;
  final String? name;
  final String? address;
  final int? price;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name ?? 'Detail Kos')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kos ID: $kosId'),
            if (name != null) ...[
              const SizedBox(height: 8),
              Text('Nama: $name', style: Theme.of(context).textTheme.titleMedium),
            ],
            if (address != null) ...[
              const SizedBox(height: 4),
              Text('Alamat: $address'),
            ],
            if (price != null) ...[
              const SizedBox(height: 4),
              Text('Harga: Rp $price / bulan'),
            ],
          ],
        ),
      ),
    );
  }
}
