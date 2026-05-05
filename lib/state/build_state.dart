import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hardware_models.dart';

class BuildState extends ChangeNotifier {
  List<Cpu> allCpus = [];
  List<Motherboard> allMotherboards = [];
  List<Gpu> allGpus = [];
  List<Ram> allRams = [];
  List<Storage> allStorages = [];
  List<Psu> allPsus = [];

  Motherboard? selectedMotherboard;
  Cpu? selectedCpu;
  Gpu? selectedGpu;
  Ram? selectedRam;
  Storage? selectedStorage;
  Psu? selectedPsu;

  Future<void> loadHardwareData() async {
    try {
      final String response = await rootBundle.loadString('assets/hardware_db.json');
      final data = await json.decode(response);

      // Verileri çekerken tdp_watt hatası almamak için güvenli dönüşüm yapıyoruz
      allCpus = (data['cpus'] as List).map((i) => Cpu.fromJson(i)).toList();
      allMotherboards = (data['motherboards'] as List).map((i) => Motherboard.fromJson(i)).toList();
      allGpus = (data['gpus'] as List).map((i) => Gpu.fromJson(i)).toList();
      allRams = (data['rams'] as List).map((i) => Ram.fromJson(i)).toList();
      allStorages = (data['storages'] as List).map((i) => Storage.fromJson(i)).toList();
      allPsus = (data['psus'] as List).map((i) => Psu.fromJson(i)).toList();
      
      notifyListeners();
    } catch (e) {
      print("Veri yükleme hatası: $e");
    }
  }

  // Filtreler
  List<Cpu> get compatibleCpus {
    if (selectedMotherboard == null) return allCpus;
    return allCpus.where((cpu) => cpu.socket == selectedMotherboard!.socket).toList();
  }

  List<Ram> get compatibleRams {
    if (selectedMotherboard == null) return allRams;
    return allRams.where((ram) => ram.type == selectedMotherboard!.ramType).toList();
  }

  // Seçim Metotları
  void selectMotherboard(Motherboard mb) {
    selectedMotherboard = mb;
    if (selectedCpu != null && selectedCpu!.socket != mb.socket) selectedCpu = null;
    if (selectedRam != null && selectedRam!.type != mb.ramType) selectedRam = null;
    notifyListeners();
  }

  void selectCpu(Cpu cpu) { selectedCpu = cpu; notifyListeners(); }
  void selectGpu(Gpu gpu) { selectedGpu = gpu; notifyListeners(); }
  void selectRam(Ram ram) { selectedRam = ram; notifyListeners(); }
  void selectStorage(Storage storage) { selectedStorage = storage; notifyListeners(); }
  void selectPsu(Psu psu) { selectedPsu = psu; notifyListeners(); }

  // Kayıt Sistemi
  Future<void> saveSystem(String systemName) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, String> systemData = {
      'name': systemName,
      'motherboard': selectedMotherboard?.model ?? "",
      'cpu': selectedCpu?.model ?? "",
      'gpu': selectedGpu?.model ?? "",
    };
    List<String> savedSystems = prefs.getStringList('saved_builds') ?? [];
    savedSystems.add(json.encode(systemData));
    await prefs.setStringList('saved_builds', savedSystems);
    notifyListeners();
  }
}