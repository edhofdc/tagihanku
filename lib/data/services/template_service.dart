import 'package:flutter/material.dart';

class BillTemplate {
  final String name;
  final String category;
  final IconData icon;
  final double? defaultAmount;
  final String? defaultNotes;

  BillTemplate({
    required this.name,
    required this.category,
    required this.icon,
    this.defaultAmount,
    this.defaultNotes,
  });
}

class TemplateService {
  static List<BillTemplate> getPopularTemplates() {
    return [
      BillTemplate(
        name: 'PLN (Electricity)',
        category: 'Electricity',
        icon: Icons.bolt,
        defaultNotes: 'ID Pelanggan: ',
      ),
      BillTemplate(
        name: 'PDAM (Water)',
        category: 'Water',
        icon: Icons.water_drop,
        defaultNotes: 'No. Meter: ',
      ),
      BillTemplate(
        name: 'IndiHome / WiFi',
        category: 'Internet',
        icon: Icons.wifi,
        defaultAmount: 350000,
      ),
      BillTemplate(
        name: 'Netflix',
        category: 'Streaming Subscription',
        icon: Icons.movie_filter,
        defaultAmount: 186000,
      ),
      BillTemplate(
        name: 'Spotify',
        category: 'Streaming Subscription',
        icon: Icons.music_note,
        defaultAmount: 54990,
      ),
      BillTemplate(
        name: 'BPJS Kesehatan',
        category: 'Insurance',
        icon: Icons.health_and_safety,
        defaultAmount: 150000,
      ),
      BillTemplate(
        name: 'YouTube Premium',
        category: 'Streaming Subscription',
        icon: Icons.play_circle_fill,
        defaultAmount: 59000,
      ),
      BillTemplate(
        name: 'Credit Card',
        category: 'Credit Card',
        icon: Icons.credit_card,
      ),
    ];
  }
}
