import 'package:flutter/material.dart';
// Jangan lupa import file service-nya agar bisa dipakai
import '../services/gemini_service.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  // Controller untuk mengambil teks dari TextField
  final TextEditingController _ingredientsController = TextEditingController();
  
  // Variabel untuk menyimpan teks hasil dari AI. Teks awal adalah instruksi.
  String _result = "Masukkan bahan yang tersedia di kulkasmu (misal: Telur, Sawi, Tahu), dan AI akan memberikan ide resep!";
  
  // Status loading untuk mengubah tombol menjadi spinner
  bool _isLoading = false;

  // Membua instance dari service yang sudah kita buat
  final GeminiService _geminiService = GeminiService();

  // Fungsi yang dipanggil saat tombol ditekan
  Future<void> _handleGenerateButton() async {
    // Cegah pengiriman jika input kosong
    if (_ingredientsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi dulu bahan-bahannya ya!')),
      );
      return;
    }
    
    // Tutup keyboard agar tampilan lebih rapi
    FocusScope.of(context).unfocus();

    // Ubah status menjadi loading dan update teks sementara
    setState(() {
      _isLoading = true;
      _result = "Sedang meracik ide resep di dapur AI...";
    });

    // Panggil fungsi getRecipe dari GeminiService
    // Kita menggunakan 'await' karena ini proses asynchronous (butuh waktu)
    String response = await _geminiService.getRecipe(_ingredientsController.text);

    // Setelah selesai, matikan status loading dan tampilkan hasilnya
    setState(() {
      _isLoading = false;
      _result = response;
    });
  }

  @override
  void dispose() {
    // Bersihkan controller saat layar ditutup untuk mencegah memory leak
    _ingredientsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil warna tema utama (Deep Orange)
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍳 QuickBites AI', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Bagian Input ---
            const Text(
              "Bahan apa yang kamu punya?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ingredientsController,
              maxLines: 3, // Agar kotak input agak tinggi
              decoration: InputDecoration(
                hintText: "Contoh: 2 butir telur, sisa nasi semalam, bawang merah...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 20),

            // --- Tombol Aksi ---
            SizedBox(
              height: 55,
              child: ElevatedButton(
                // Jika sedang loading, tombol tidak bisa ditekan (null)
                onPressed: _isLoading ? null : _handleGenerateButton,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                // Logika tampilan tombol: Jika loading tampilkan spinner, jika tidak tampilkan teks/ikon
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu),
                          SizedBox(width: 10),
                          Text("Cari Ide Resep!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 30),

            // --- Bagian Hasil ---
            const Text(
              "Hasil Resep:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // Expanded agar area hasil mengisi sisa layar
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50, // Memberi warna latar oranye muda
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                // SingleChildScrollView agar bisa di-scroll jika resepnya panjang
                child: SingleChildScrollView(
                  child: Text(
                    _result,
                    style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}