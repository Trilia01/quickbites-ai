import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // LOAD .env
  runApp(const QuickBitesApp());
}

class QuickBitesApp extends StatelessWidget {
  const QuickBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickBites AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const RecipeGeneratorScreen(),
    );
  }
}

class RecipeGeneratorScreen extends StatefulWidget {
  const RecipeGeneratorScreen({super.key});

  @override
  State<RecipeGeneratorScreen> createState() => _RecipeGeneratorScreenState();
}

class _RecipeGeneratorScreenState extends State<RecipeGeneratorScreen> {
  final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  final TextEditingController _ingredientsController = TextEditingController();
  String _result =
      "Tuliskan bahan yang kamu punya, dan AI akan mencarikan resepnya!";
  bool _isLoading = false;

  Future<void> _generateRecipe() async {
    if (_ingredientsController.text.isEmpty) return;

    if (_apiKey.isEmpty) {
      setState(() {
        _result = "❌ API Key tidak ditemukan. Cek file .env!";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = "🍳 Sedang meracik resep lezat untukmu...";
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-3-flash-preview',
        apiKey: _apiKey,
      );

      final prompt =
          "Saya punya bahan-bahan ini: ${_ingredientsController.text}. "
          "Berikan 1 ide resep masakan yang sederhana, "
          "sebutkan nama masakan dan cara singkat membuatnya "
          "dalam bahasa Indonesia.";

      final response =
          await model.generateContent([Content.text(prompt)]);

      setState(() {
        _result = response.text ?? "AI tidak memberikan respon.";
      });
    } catch (e) {
      setState(() {
        _result =
            "❌ Terjadi kesalahan. Pastikan API Key benar dan koneksi internet lancar.\n\n$e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🍳 QuickBites AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Masak apa hari ini?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ingredientsController,
              decoration: const InputDecoration(
                hintText: "Contoh: Telur, Kecap, Bawang Putih",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      BorderSide(color: Colors.deepOrange, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _generateRecipe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Cari Resep!"),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: Colors.deepOrange.shade100),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _result,
                    style:
                        const TextStyle(fontSize: 16, height: 1.5),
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
