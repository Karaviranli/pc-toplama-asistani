import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/build_state.dart';
import '../models/hardware_models.dart';

// Artık Arama yapabilmek için StatefulWidget kullanıyoruz
class PickerScreen extends StatefulWidget {
  final String title;
  final String type; // 'motherboard', 'cpu', 'gpu', 'ram', vs.

  const PickerScreen({super.key, required this.title, required this.type});

  @override
  State<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends State<PickerScreen> {
  String _searchQuery = "";
  String _selectedBrand = "Tümü"; // Kategori/Marka filtresi

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<BuildState>(context);

    // 1. Önce listeyi çek
    List<dynamic> allItems = [];
    if (widget.type == 'motherboard') {
      allItems = state.allMotherboards;
    } else if (widget.type == 'cpu') {
      allItems = state.compatibleCpus;
    } else if (widget.type == 'gpu') {
      allItems = state.allGpus;
    } else if (widget.type == 'ram') {
      allItems = state.compatibleRams; // Uyumlu RAM'ler gelir
    } else if (widget.type == 'storage') {
      allItems = state.allStorages;
    } else if (widget.type == 'psu') {
      allItems = state.allPsus;
    }
    // RAM, Storage vb. eklendiğinde buraya else if ile ekleyeceksin

    // 2. Dinamik Filtreleme ve Arama İşlemi (Binlerce veri için hayat kurtarır)
    List<dynamic> filteredItems = allItems.where((item) {
      // Arama filtresi
      bool matchesSearch = item.model.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                           item.brand.toLowerCase().contains(_searchQuery.toLowerCase());
      // Marka kategorisi filtresi
      bool matchesBrand = _selectedBrand == "Tümü" || item.brand == _selectedBrand;
      
      return matchesSearch && matchesBrand;
    }).toList();

    // 3. Marka butonları için dinamik liste oluştur (Veritabanındaki markaları benzersiz olarak alır)
    List<String> brands = ["Tümü"];
    brands.addAll(allItems.map((e) => e.brand.toString()).toSet().toList());

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ARAMA ÇUBUĞU (SEARCH BAR)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value; // Yazdıkça listeyi anında günceller
                });
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Marka veya model arayın...",
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.tealAccent),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // KATEGORİ (MARKA) FİLTRE BUTONLARI (CHIPS)
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: brands.length,
              itemBuilder: (context, index) {
                final brand = brands[index];
                final isSelected = _selectedBrand == brand;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(brand, style: TextStyle(color: isSelected ? Colors.black : Colors.white)),
                    selected: isSelected,
                    selectedColor: Colors.tealAccent,
                    backgroundColor: const Color(0xFF2A2A2A),
                    onSelected: (selected) {
                      setState(() {
                        _selectedBrand = brand;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          
          const Divider(color: Colors.grey, height: 32),

          // LİSTELEME EKRANI
          Expanded(
            child: filteredItems.isEmpty
                ? const Center(child: Text("Aradığınız kriterde parça bulunamadı.", style: TextStyle(color: Colors.grey, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return Card(
                        color: const Color(0xFF1E1E1E),
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.tealAccent.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Text(item.model, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          // PickerScreen içindeki ListTile'ın subtitle kısmını bul ve değiştir:
                          subtitle: Text(
                            "${item.brand} " + 
                            (widget.type == 'motherboard' ? "| Soket: ${item.socket}" : "") +
                            (widget.type == 'psu' ? "| Kapasite: ${item.wattage}W" : "") +
                            (widget.type == 'cpu' || widget.type == 'gpu' || widget.type == 'ram' || widget.type == 'storage' 
                                ? "| ${item.tdpWatt}W" : ""),
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: const Icon(Icons.add_circle_outline, color: Colors.tealAccent),
                          onTap: () {
                            if (widget.type == 'motherboard') state.selectMotherboard(item as Motherboard);
                            else if (widget.type == 'cpu') state.selectCpu(item as Cpu);
                            else if (widget.type == 'gpu') state.selectGpu(item as Gpu);
                            else if (widget.type == 'ram') state.selectRam(item as Ram);
                            else if (widget.type == 'storage') state.selectStorage(item as Storage);
                            else if (widget.type == 'psu') state.selectPsu(item as Psu);
                            Navigator.pop(context);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}