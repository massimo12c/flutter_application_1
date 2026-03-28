import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class AppColors {
  static const background = Color(0xFFF3F4F6);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF111827);
  static const subtitle = Color(0xFF6B7280);
  static const orange = Color(0xFFF97316);
  static const blue = Color(0xFF3B82F6);
  static const green = Color(0xFF10B981);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riassumi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.blue,
          surface: AppColors.card,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  String _summary = '';
  bool _loading = false;
  String _currentTopic = '';
  final List<Map<String, String>> _history = [];

  Future<void> _generateSummary() async {
    final topic = _controller.text.trim();
    if (topic.isEmpty) return;

    setState(() {
      _loading = true;
      _currentTopic = topic;
    });

    // Simulating API call
    await Future.delayed(const Duration(seconds: 1));

    String result = '';
    if (topic.toLowerCase().contains('napoleone')) {
      result =
          """Napoleone Bonaparte (Ajaccio, 15 agosto 1769 – Isola di Sant'Elena, 5 maggio 1821) è stato un politico e generale francese, fondatore del Primo Impero francese e protagonista della prima fase della storia contemporanea europea, detta "età napoleonica".

Il Codice Napoleonico
Uno dei contributi più duraturi di Napoleone fu il Codice Civile del 1804, che stabilì l'uguaglianza dei cittadini di fronte alla legge, il diritto alla proprietà privata e la laicità dello Stato.

La Campagna di Russia e il Declino
La sua parabola discendente iniziò con la disastrosa campagna di Russia (1812), dove la Grande Armata fu decimata dal freddo e dalla fame.

Eredità Storica
Napoleone non fu solo un conquistatore, ma un riformatore che modernizzò l'Europa, introducendo concetti come la meritocrazia.""";
    } else {
      result = """Ecco un riassunto dettagliato su "$topic":

Questo argomento è di fondamentale importanza nel contesto attuale. L'analisi richiede una comprensione approfondita delle sue origini e evoluzioni.

Punto 1: Origini e Contesto
Le radici si possono trovare in vari fattori socio-economici che hanno influenzato la percezione collettiva.

Punto 2: Sviluppo e Impatto
Nel corso degli anni, si è assistito a una crescita esponenziale dell'interesse verso questo tema.""";
    }

    setState(() {
      _summary = result;
      _loading = false;
    });
  }

  void _saveSummary() {
    if (_summary.isEmpty) return;
    setState(() {
      _history.insert(0, {
        'topic': _currentTopic,
        'content': _summary,
        'date': DateTime.now().toString().split(' ')[0],
      });
      _summary = '';
      _controller.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Riassunto salvato in cronologia!')),
    );
  }

  void _deleteHistoryItem(int index) {
    setState(() {
      _history.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Riassunto eliminato')),
    );
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Icon(
                    Icons.nightlight_round,
                    color: AppColors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'BUONASERA',
                    style: TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Riassumi.',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                  height: 1.1,
                ),
              ),
              const Text(
                '"Oggi è un nuovo inizio."',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.subtitle,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 40),

              // Search Card (Pillola e Tasto Circolare)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 40,
                  horizontal: 25,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(45),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.add, color: AppColors.blue, size: 24),
                            SizedBox(width: 12),
                            Text(
                              'Riassumi ora',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'HISTORY (${_history.length})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      padding: const EdgeInsets.only(
                        left: 25,
                        right: 10,
                        top: 5,
                        bottom: 5,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: const InputDecoration(
                                hintText: 'Cosa vuoi riassumere?',
                                border: InputBorder.none,
                                hintStyle: TextStyle(color: AppColors.subtitle),
                              ),
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          GestureDetector(
                            onTap: _loading ? null : _generateSummary,
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.blue,
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.blue.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: _loading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.search,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Result Card
              if (_summary.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _currentTopic,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: _saveSummary,
                            icon: const Icon(Icons.save, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.green,
                              padding: const EdgeInsets.all(10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _summary,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Integration Grid (Wikipedia, AI Chat, etc)
              Row(
                children: [
                  Expanded(
                    child: _buildGridItem(
                      'WIKIPEDIA',
                      'Approfondisci',
                      Icons.menu_book_rounded,
                      const Color(0xFFE0F2FE),
                      AppColors.blue,
                      () => _launchUrl(
                        'https://it.wikipedia.org/wiki/$_currentTopic',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildGridItem(
                      'AI CHAT',
                      'Chiedi',
                      Icons.chat_bubble_outline_rounded,
                      const Color(0xFFDCFCE7),
                      AppColors.green,
                      () => _launchUrl('https://chatgpt.com'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildGridItem(
                      'YOUTUBE',
                      'Guarda',
                      Icons.play_circle_outline_rounded,
                      const Color(0xFFFFEDD5),
                      AppColors.orange,
                      () => _launchUrl('https://www.youtube.com'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildGridItem(
                      'GOOGLE',
                      'Cerca',
                      Icons.language_rounded,
                      const Color(0xFFF3F4F6),
                      AppColors.subtitle,
                      () => _launchUrl('https://www.google.com'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // History Section
              if (_history.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.history, color: AppColors.blue),
                        const SizedBox(width: 8),
                        const Text(
                          'I TUOI RIASSUNTI',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final item = _history[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Dismissible(
                              key: Key('${item['topic']}_$index'),
                              direction: DismissDirection.up,
                              onDismissed: (direction) {
                                _deleteHistoryItem(index);
                              },
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Center(
                                  child: Icon(Icons.delete, color: Colors.white),
                                ),
                              ),
                              child: Container(
                                width: 250,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['topic'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.text,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['date'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.subtitle,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Expanded(
                                      child: Text(
                                        item['content'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.text,
                                          height: 1.4,
                                        ),
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Center(
                                      child: Text(
                                        '↑ Scorri su per eliminare',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.subtitle.withOpacity(0.6),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),

              // Footer
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            color: AppColors.subtitle,
                            size: 14,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '25 MARZO 2026',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.subtitle,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'CUSTODISCI IL TUO TEMPO, OGNI GIORNO.',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.subtitle,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(
    String label,
    String value,
    IconData icon,
    Color bg,
    Color accent,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Column(
          children: [
            Icon(icon, color: accent, size: 32),
            const SizedBox(height: 15),
            Text(
              label,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
