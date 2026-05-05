import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/build_state.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<BuildState>(context);
    
    // Parçaların seçildiğinden emin oluyoruz (Hata almamak için)
    final cpu = state.selectedCpu!;
    final gpu = state.selectedGpu!;
    final ram = state.selectedRam!;
    final storage = state.selectedStorage!;
    final psu = state.selectedPsu!;

    // MATEMATİKSEL HESAPLAMALAR
    // 1. PSU Hesaplama: Tüm seçili parçaların TDP değerlerini topla + 50W (Anakart/Fanlar)
    int totalWatt = cpu.tdpWatt + gpu.tdpWatt + ram.tdpWatt + storage.tdpWatt + 50;
    int recommendedPsu = (totalWatt * 1.2).ceil();

    // 2. Darboğaz Hesaplama: İşlemci ve Ekran kartı performans skorları arasındaki fark
    int scoreDifference = (cpu.performanceScore - gpu.performanceScore).abs();
    
    // Darboğaz mantığı: Fark 10'dan büyükse darboğaz başlar.
    String bottleneckText = "Sistem Uyumlu! Darboğaz yaşanmaz.";
    Color bottleneckColor = Colors.tealAccent;
    double bottleneckPercent = 0.0;

    if (scoreDifference > 10) {
      bottleneckPercent = (scoreDifference / 100).clamp(0.0, 1.0);
      if (cpu.performanceScore < gpu.performanceScore) {
        bottleneckText = "İşlemciniz Ekran Kartınıza göre zayıf. %${(bottleneckPercent * 100).toInt()} oranında darboğaz (Bottleneck) yaşayabilirsiniz.";
        bottleneckColor = Colors.redAccent;
      } else {
        bottleneckText = "Ekran Kartınız İşlemcinize göre zayıf. İşlemciniz tam potansiyelinde çalışmayacaktır.";
        bottleneckColor = Colors.orangeAccent;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analiz Raporu", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Darboğaz Sonuç Kartı
            _buildResultCard(
              title: "Darboğaz (Bottleneck) Analizi",
              content: bottleneckText,
              icon: Icons.speed,
              color: bottleneckColor,
            ),
            const SizedBox(height: 16),
            
            // PSU Sonuç Kartı
            _buildResultCard(
              title: "Önerilen Güç Kaynağı (PSU)",
              content: "Sisteminizin maksimum güç tüketimi yaklaşık $totalWatt W.\nGüvenli bir kullanım için minimum $recommendedPsu W 80+ bir güç kaynağı tercih etmelisiniz.\nŞu anki seçiminiz: ${psu.wattage}W",
              icon: Icons.electrical_services,
              color: Colors.amberAccent,
            ),
            const SizedBox(height: 32),

            // Seçilen Parçalar Özeti
            const Text("Sistem Özeti", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            _buildSummaryRow("Anakart", state.selectedMotherboard!.model),
            _buildSummaryRow("İşlemci", cpu.model),
            _buildSummaryRow("Ekran Kartı", gpu.model),
            _buildSummaryRow("RAM", ram.model),
            _buildSummaryRow("Depolama", storage.model),
            _buildSummaryRow("Güç Kaynağı", psu.model),

            const SizedBox(height: 32),

            // Kaydet Butonu - Listenin içinde doğru konumda
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.tealAccent),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.save_alt, color: Colors.tealAccent),
                label: const Text("SİSTEMİ KAYDET", style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
                onPressed: () => _showSaveDialog(context, state),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // Şık Rapor Kartı Tasarımı
  Widget _buildResultCard({required String title, required String content, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(content, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Özet Satırı Tasarımı
  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showSaveDialog(BuildContext context, BuildState state) {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Sistemi Kaydet", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Sistem adı (Örn: Oyun Bilgisayarım)",
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                state.saveSystem(controller.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sistem başarıyla kaydedildi!")));
              }
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }
}