class Cpu {
  final String id;
  final String brand;
  final String model;
  final String socket;
  final int tdpWatt;
  final int performanceScore;

  Cpu({required this.id, required this.brand, required this.model, required this.socket, required this.tdpWatt, required this.performanceScore});

  factory Cpu.fromJson(Map<String, dynamic> json) {
    return Cpu(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      socket: json['socket'],
      tdpWatt: json['tdp_watt'],
      performanceScore: json['performance_score'],
    );
  }
}

class Motherboard {
  final String id;
  final String brand;
  final String model;
  final String socket;
  final String ramType;

  Motherboard({required this.id, required this.brand, required this.model, required this.socket, required this.ramType});

  factory Motherboard.fromJson(Map<String, dynamic> json) {
    return Motherboard(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      socket: json['socket'],
      ramType: json['ram_type'],
    );
  }
}

class Gpu {
  final String id;
  final String brand;
  final String model;
  final int tdpWatt;
  final int performanceScore;

  Gpu({required this.id, required this.brand, required this.model, required this.tdpWatt, required this.performanceScore});

  factory Gpu.fromJson(Map<String, dynamic> json) {
    return Gpu(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      tdpWatt: json['tdp_watt'],
      performanceScore: json['performance_score'],
    );
  }
}

class Ram {
  final String id;
  final String brand;
  final String model;
  final String type; // DDR4, DDR5 vs.
  final int tdpWatt;

  Ram({required this.id, required this.brand, required this.model, required this.type, required this.tdpWatt});

  factory Ram.fromJson(Map<String, dynamic> json) {
    return Ram(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      type: json['type'],
      tdpWatt: json['tdp_watt'] ?? 5, // JSON'da yazmazsa varsayılan 5W
    );
  }
}

class Storage {
  final String id;
  final String brand;
  final String model;
  final String type; // NVMe, SATA vs.
  final int tdpWatt;

  Storage({required this.id, required this.brand, required this.model, required this.type, required this.tdpWatt});

  factory Storage.fromJson(Map<String, dynamic> json) {
    return Storage(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      type: json['type'],
      tdpWatt: json['tdp_watt'] ?? 8,
    );
  }
}

// Psu sınıfını bul ve sadece bu kısmı güncelle
class Psu {
  final String id;
  final String brand;
  final String model;
  final int wattage;
  final String rating;
  final int tdpWatt = 0; // Hata vermemesi için PSU tüketimini 0 olarak sabitliyoruz

  Psu({required this.id, required this.brand, required this.model, required this.wattage, required this.rating});

  factory Psu.fromJson(Map<String, dynamic> json) {
    return Psu(
      id: json['id'],
      brand: json['brand'],
      model: json['model'],
      wattage: json['wattage'],
      rating: json['rating'] ?? "",
    );
  }
}