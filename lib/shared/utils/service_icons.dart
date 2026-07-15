import 'package:flutter/material.dart';

/// Maps service names to Material Icons, equivalent to getServiceIcon in the React mockup.
class ServiceIcons {
  ServiceIcons._();

  static IconData getIcon(String serviceName) {
    switch (serviceName) {
      case 'Electrician':
        return Icons.flash_on;
      case 'Plumber':
        return Icons.water_drop;
      case 'Carpenter':
        return Icons.carpenter;
      case 'Painter':
        return Icons.palette;
      case 'AC & Cooling Repair':
        return Icons.ac_unit;
      case 'Appliance Repair':
        return Icons.microwave;
      case 'Door & Lock Repair':
        return Icons.lock;
      case 'Gardening & Lawn Care':
        return Icons.grass;
      case 'Pest Control':
        return Icons.bug_report;
      case 'Disinfection & Sanitation':
        return Icons.cleaning_services;
      case 'Home Cleaning':
        return Icons.home;
      case 'Office & Commercial Cleaning':
        return Icons.business;
      case 'Car Wash (At Home)':
        return Icons.directions_car;
      case 'Furniture Moving':
        return Icons.inventory_2;
      case 'Delivery & Courier Services':
        return Icons.local_shipping;
      case 'Barber at Home':
        return Icons.content_cut;
      case 'Beauty / Makeup Artist':
        return Icons.auto_awesome;
      case 'Tailor / Clothes Repair':
        return Icons.checkroom;
      case 'CCTV & Security Systems':
        return Icons.security;
      case 'Smart Home Setup & Repair':
        return Icons.tv;
      case 'Swimming Pool Maintenance':
        return Icons.pool;
      case 'Interior Decoration':
        return Icons.lightbulb;
      case 'Laundry & Ironing':
        return Icons.local_laundry_service;
      case 'Customized Request':
        return Icons.more_horiz;
      default:
        return Icons.build;
    }
  }

  /// Category groupings matching the React mockup's workerCategories
  static List<ServiceCategory> get allCategories => [
        ServiceCategory(
          header: '🛠 Home Repair & Maintenance',
          key: 'homeRepair',
          icon: Icons.build,
          services: [
            'Electrician',
            'Plumber',
            'Carpenter',
            'Painter',
            'AC & Cooling Repair',
            'Appliance Repair',
            'Door & Lock Repair',
            'Gardening & Lawn Care',
          ],
        ),
        ServiceCategory(
          header: '🧹 Cleaning & Sanitation',
          key: 'cleaning',
          icon: Icons.home,
          services: [
            'Home Cleaning',
            'Office & Commercial Cleaning',
            'Pest Control',
            'Disinfection & Sanitation',
          ],
        ),
        ServiceCategory(
          header: '💆 Personal & Lifestyle Services',
          key: 'lifestyle',
          icon: Icons.content_cut,
          services: [
            'Barber at Home',
            'Beauty / Makeup Artist',
            'Tailor / Clothes Repair',
            'Laundry & Ironing',
          ],
        ),
        ServiceCategory(
          header: '🚙 Vehicle Services',
          key: 'vehicle',
          icon: Icons.directions_car,
          services: ['Car Wash (At Home)'],
        ),
        ServiceCategory(
          header: '🚚 Moving & Logistics',
          key: 'moving',
          icon: Icons.local_shipping,
          services: [
            'Furniture Moving',
            'Delivery & Courier Services',
          ],
        ),
        ServiceCategory(
          header: '💡 Other Services',
          key: 'other',
          icon: Icons.more_horiz,
          services: [
            'CCTV & Security Systems',
            'Smart Home Setup & Repair',
            'Swimming Pool Maintenance',
            'Interior Decoration',
            'Customized Request',
          ],
        ),
      ];

  /// Get a short display name for category grid
  static String getCategoryDisplayName(String header) {
    // All headers start with an emoji and a space. We split by space and skip the first item to safely remove the emoji.
    String cleanHeader = header.split(' ').skip(1).join(' ');
    
    return cleanHeader
        .replaceAll('& Maintenance', '')
        .replaceAll('& Sanitation', '')
        .replaceAll('& Logistics', '')
        .replaceAll('& Lifestyle Services', '')
        .trim()
        .split(' ')
        .take(2)
        .join(' ');
  }
}

class ServiceCategory {
  final String header;
  final String key;
  final IconData icon;
  final List<String> services;

  const ServiceCategory({
    required this.header,
    required this.key,
    required this.icon,
    required this.services,
  });
}
