class ClientModel {
  final String id;
  final String name;
  final String accountNumber;
  final String meterNumber;
  final String phone;
  final String address;
  final double lastReading;
  final DateTime lastReadingDate;
  final List<MonthlyUsage> monthlyUsage;
  final double latitude;
  final double longitude;

  const ClientModel({
    required this.id,
    required this.name,
    required this.accountNumber,
    required this.meterNumber,
    required this.phone,
    required this.address,
    required this.lastReading,
    required this.lastReadingDate,
    required this.monthlyUsage,
    required this.latitude,
    required this.longitude,
  });
}

class MonthlyUsage {
  final String month;
  final double units;

  const MonthlyUsage({required this.month, required this.units});
}

// Mock data for demo
class MockData {
  static final List<ClientModel> clients = [
    ClientModel(
      id: '001',
      name: 'Jane Wanjiku',
      accountNumber: 'ACC-2024-001',
      meterNumber: 'MTR-00451',
      phone: '+254712345678',
      address: 'House 14, Kilimani Estate',
      lastReading: 1240.0,
      lastReadingDate: DateTime(2025, 4, 15),
      monthlyUsage: const [
        MonthlyUsage(month: 'Feb', units: 18),
        MonthlyUsage(month: 'Mar', units: 22),
        MonthlyUsage(month: 'Apr', units: 20),
      ],
      latitude: -1.2921,
      longitude: 36.8219,
    ),
    ClientModel(
      id: '002',
      name: 'Peter Kamau',
      accountNumber: 'ACC-2024-002',
      meterNumber: 'MTR-00452',
      phone: '+254723456789',
      address: 'Plot 7, Westlands Road',
      lastReading: 865.0,
      lastReadingDate: DateTime(2025, 4, 15),
      monthlyUsage: const [
        MonthlyUsage(month: 'Feb', units: 14),
        MonthlyUsage(month: 'Mar', units: 16),
        MonthlyUsage(month: 'Apr', units: 15),
      ],
      latitude: -1.2683,
      longitude: 36.8059,
    ),
    ClientModel(
      id: '003',
      name: 'Sarah Njeri',
      accountNumber: 'ACC-2024-003',
      meterNumber: 'MTR-00453',
      phone: '+254734567890',
      address: '23 Ngong Road, South B',
      lastReading: 2100.0,
      lastReadingDate: DateTime(2025, 4, 15),
      monthlyUsage: const [
        MonthlyUsage(month: 'Feb', units: 32),
        MonthlyUsage(month: 'Mar', units: 28),
        MonthlyUsage(month: 'Apr', units: 35),
      ],
      latitude: -1.3094,
      longitude: 36.8093,
    ),
    ClientModel(
      id: '004',
      name: 'David Mwangi',
      accountNumber: 'ACC-2024-004',
      meterNumber: 'MTR-00454',
      phone: '+254745678901',
      address: 'Unit 5, Lavington Green',
      lastReading: 540.0,
      lastReadingDate: DateTime(2025, 4, 15),
      monthlyUsage: const [
        MonthlyUsage(month: 'Feb', units: 9),
        MonthlyUsage(month: 'Mar', units: 11),
        MonthlyUsage(month: 'Apr', units: 10),
      ],
      latitude: -1.2811,
      longitude: 36.7714,
    ),
  ];
}
