import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/models/kos_model.dart';

class DetailKosScreen extends StatelessWidget {
  final KosModel kos;

  const DetailKosScreen({
    super.key,
    required this.kos,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    final formattedPrice = '${currencyFormatter.format(kos.pricePerMonth)} / bulan';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          kos.name,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                'assets/images/kos_placeholder.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      size: 48,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kos.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formattedPrice,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Divider(height: 32),
                  _buildSectionHeader(
                    context,
                    icon: Icons.location_on,
                    title: 'Lokasi',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kos.location,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                  ),
                  const Divider(height: 32),
                  _buildSectionHeader(
                    context,
                    icon: Icons.description,
                    title: 'Deskripsi',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kos.description != null && kos.description!.trim().isNotEmpty
                        ? kos.description!
                        : 'Tidak ada deskripsi tambahan.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                  ),
                  const Divider(height: 32),
                  _buildSectionHeader(
                    context,
                    icon: Icons.list_alt,
                    title: 'Fasilitas',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kos.facilities,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
