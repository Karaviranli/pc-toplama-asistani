import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/build_state.dart';
import '../services/ad_service.dart'; // Reklam servisini ekledik
import 'picker_screen.dart';
import 'report_screen.dart';

class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<BuildState>(context);

    // Tüm parçaların seçilip seçilmediğini kontrol ediyoruz
    bool isSystemReady = state.selectedMotherboard != null &&
        state.selectedCpu != null &&
        state.selectedGpu != null &&
        state.selectedRam != null &&
        state.selectedStorage != null &&
        state.selectedPsu != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sistem Atölyesi", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSlot(
              context,
              title: "Anakart",
              subtitle: state.selectedMotherboard?.model ?? "Anakart Seçin",
              icon: Icons.grid_view_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "Anakart Seç", type: "motherboard"))),
            ),
            const SizedBox(height: 16),
            _buildSlot(
              context,
              title: "İşlemci (CPU)",
              subtitle: state.selectedCpu?.model ?? "İşlemci Seçin",
              icon: Icons.developer_board,
              onTap: () {
                if (state.selectedMotherboard == null) {
                  _showError(context, "Önce Anakart seçmelisiniz!");
                  return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "İşlemci Seç", type: "cpu")));
              },
            ),
            const SizedBox(height: 16),
            _buildSlot(
              context,
              title: "Ekran Kartı (GPU)",
              subtitle: state.selectedGpu?.model ?? "Ekran Kartı Seçin",
              icon: Icons.videogame_asset_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "Ekran Kartı Seç", type: "gpu"))),
            ),
            const SizedBox(height: 16),
            _buildSlot(
              context,
              title: "RAM (Bellek)",
              subtitle: state.selectedRam?.model ?? "RAM Seçin",
              icon: Icons.memory_outlined,
              onTap: () {
                if (state.selectedMotherboard == null) {
                  _showError(context, "Önce Anakart seçmelisiniz!");
                  return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "RAM Seç", type: "ram")));
              },
            ),
            const SizedBox(height: 16),
            _buildSlot(
              context,
              title: "Depolama (SSD/HDD)",
              subtitle: state.selectedStorage?.model ?? "Depolama Seçin",
              icon: Icons.storage_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "Depolama Seç", type: "storage"))),
            ),
            const SizedBox(height: 16),
            _buildSlot(
              context,
              title: "Güç Kaynağı (PSU)",
              subtitle: state.selectedPsu?.model ?? "Güç Kaynağı Seçin",
              icon: Icons.power_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PickerScreen(title: "Güç Kaynağı Seç", type: "psu"))),
            ),
            
            const SizedBox(height: 40),

            // ANALİZ BUTONU
            if (isSystemReady)
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
                    // ÖNCE REKLAMI GÖSTER, REKLAM KAPANINCA RAPORA GİT
                    AdService.showInterstitial(() {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ReportScreen()),
                      );
                    });
                  },
                  child: const Text("SİSTEMİ ANALİZ ET", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSlot(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.tealAccent, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }
}