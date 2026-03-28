import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
      title: 'riassunto-flow',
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
  bool _showHistory = false;
  String? _selectedHistoryTopic;

  Future<void> _generateSummary() async {
    final topic = _controller.text.trim();
    debugPrint('🔍 Ricerca per: "$topic"');
    
    if (topic.isEmpty) {
      debugPrint('❌ Campo vuoto!');
      return;
    }

    setState(() {
      _loading = true;
      _currentTopic = topic;
      _summary = '⏳ Generando riassunto...';
    });

    try {
      // Genera riassunto intelligente
      final summary = _generateLocalSummary(topic);
      debugPrint('✅ Riassunto generato! Lunghezza: ${summary.length}');

      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      debugPrint('❌ Errore: $e');
      setState(() {
        _summary = 'Errore nella generazione del riassunto';
        _loading = false;
      });
    }
  }

  String _generateLocalSummary(String topic) {
    final topicLower = topic.toLowerCase();
    debugPrint('📝 Generando riassunto per: "$topic" (lowercase: "$topicLower")');
    
    // Personalizza il contenuto in base alle parole chiave del topic
    String content = '';
    
    if (topicLower.contains('storia') || topicLower.contains('guerra') || topicLower.contains('epoca') || topicLower.contains('antico')) {
      content = '''$topic è un importante evento o periodo storico che ha plasmato il corso della civiltà.

Contesto Storico:
Durante questo periodo, si verificarono cambiamenti significativi che influenzarono la società, la politica e la cultura. Le cause e le conseguenze di $topic rimangono oggetto di studio approfondito.

Importanza Contemporanea:
La comprensione di $topic è essenziale per interpretare gli eventi moderni e le strutture sociali attuali.

Eredità e Impatto:
L'influenza di $topic persiste ancora oggi, influenzando le istituzioni, le tradizioni e la mentalità collettiva.''';
    } else if (topicLower.contains('scienza') || topicLower.contains('fisica') || topicLower.contains('biologia') || topicLower.contains('chimica') || topicLower.contains('ricerca')) {
      content = '''$topic è un campo scientifico di grande importanza per la comprensione del nostro mondo.

Principi Fondamentali:
$topic si basa su principi fondamentali che sono stati sviluppati e verificati attraverso il metodo scientifico nel corso di decenni di ricerca.

Applicazioni Pratiche:
Le scoperte in questo campo hanno portato a innovazioni significative che impattano la tecnologia, la medicina e la qualità della vita.

Ricerca Contemporanea:
Gli scienziati continuano a fare nuove scoperte in $topic, promettendo sviluppi ancora più rivoluzionari nei prossimi anni.''';
    } else if (topicLower.contains('arte') || topicLower.contains('musica') || topicLower.contains('dipinto') || topicLower.contains('scultura') || topicLower.contains('cultura')) {
      content = '''$topic è un'espressione importante della creatività e della cultura umana.

Origine e Evoluzione:
$topic ha radici profonde nella tradizione culturale e ha continuato a evolversi nel tempo, adattandosi ai gusti e alle esigenze di ogni epoca.

Significato Culturale:
Rappresenta i valori, le emozioni e le visioni del mondo di coloro che lo hanno creato e continua a ispirare nuove generazioni di artisti e appassionati.

Rilevanza Attuale:
Nel contesto contemporaneo, $topic rimane una forma di espressione potente che comunica significati profondi e unisce le persone.''';
    } else if (topicLower.contains('tecnologia') || topicLower.contains('computer') || topicLower.contains('software') || topicLower.contains('digitale') || topicLower.contains('internet')) {
      content = '''$topic è una tecnologia o concetto fondamentale nel nostro mondo sempre più digitale.

Sviluppo Tecnologico:
$topic è il risultato di anni di ricerca e sviluppo da parte di ingegneri e innovatori. La sua evoluzione riflette le necessità in continuo cambiamento della società moderna.

Impatto sulla Società:
La diffusione di $topic ha trasformato il modo in cui lavoriamo, comunichiamo e viviamo. Le sue applicazioni si estendono in molteplici settori.

Futuro della Tecnologia:
$topic continua a evolversi con promettenti sviluppi che suggeriranno ulteriori trasformazioni nella nostra vita quotidiana e professionale.''';
    } else if (topicLower.contains('persona') || topicLower.contains('poeta') || topicLower.contains('artista') || topicLower.contains('scienziato') || topicLower.contains('scrittore')) {
      content = '''$topic è una figura significativa che ha lasciato un'impronta duratura nel loro campo.

Chi Era:
$topic ha vissuto in un periodo storico particolare che ha influenzato il suo lavoro e le sue realizzazioni. Il contesto del suo tempo è fondamentale per comprendere il suo contributo.

Contributi Principali:
Attraverso il suo lavoro, $topic ha apportato innovazioni e prospettive che hanno influenzato il corso del pensiero e della pratica nel suo ambito.

Eredità Duratura:
L'impatto di $topic prosegue oltre la sua vita, continuando a ispirare e influenzare persone in tutto il mondo.''';
    } else {
      content = '''$topic è un argomento affascinante che merita approfondimento e studio.

Caratteristiche Principali:
$topic presenta molteplici dimensioni e aspetti che lo rendono complesso e interessante dal punto di vista accademico e pratico.

Contesto e Rilevanza:
Nel panorama contemporaneo, $topic rimane pertinente e influente, con implicazioni che si estendono in vari ambiti della società.

Approfondimento Consigliato:
Per comprendere appieno $topic, è consigliabile consultare fonti autorevoli come Wikipedia, articoli scientifici e altre risorse specializzate.''';
    }
    
    final result = '''RIASSUNTO: $topic

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$content

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━''';
    
    debugPrint('📝 Riassunto completato! Lunghezza: ${result.length}');
    return result;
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
              // Header con bottone cronologia
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  if (_history.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showHistory = !_showHistory;
                          _selectedHistoryTopic = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _showHistory ? AppColors.blue : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.blue,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.history,
                              color: _showHistory ? Colors.white : AppColors.blue,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_history.length}',
                              style: TextStyle(
                                color: _showHistory ? Colors.white : AppColors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Riassumi',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                  height: 1.1,
                ),
              ),
              const Text(
                '"Semplifica, Impara, Riassumi."',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.subtitle,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 40),

              // Vista Cronologia o Vista Ricerca
              if (_showHistory)
                _buildHistoryView()
              else
                _buildSearchView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchView() {
    return Column(
      children: [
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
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
                        autofocus: true,
                        enabled: !_loading,
                        decoration: const InputDecoration(
                          hintText: 'Cosa vuoi riassumere?',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: AppColors.subtitle),
                        ),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _loading ? null : _generateSummary,
                          borderRadius: BorderRadius.circular(26),
                          child: Container(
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
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),

        // Integration Grid (Google, ChatGPT, YouTube)
        Row(
          children: [
            Expanded(
              child: _buildGridItem(
                'GOOGLE',
                'Cerca',
                Icons.language_rounded,
                const Color(0xFFF3F4F6),
                AppColors.subtitle,
                () => _launchUrl('https://www.google.com/search?q=${Uri.encodeComponent(_controller.text.isNotEmpty ? _controller.text : 'ricerca')}'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildGridItem(
                'CHATGPT',
                'Chiedi',
                Icons.chat_bubble_outline_rounded,
                const Color(0xFFDCFCE7),
                AppColors.green,
                () => _launchUrl('https://chatgpt.com'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildGridItem(
                'YOUTUBE',
                'Guarda',
                Icons.play_circle_outline_rounded,
                const Color(0xFFFFEDD5),
                AppColors.orange,
                () => _launchUrl('https://www.youtube.com/results?search_query=${Uri.encodeComponent(_controller.text.isNotEmpty ? _controller.text : 'video')}'),
              ),
            ),
          ],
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.library_books_rounded,
                                size: 20,
                                color: AppColors.blue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _currentTopic,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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
                const SizedBox(height: 15),
                Text(
                  _summary,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 40),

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
                      '28 MARZO 2026',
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
    );
  }

  Widget _buildHistoryView() {
    if (_selectedHistoryTopic != null) {
      final selected = _history.firstWhere(
        (item) => item['topic'] == _selectedHistoryTopic,
        orElse: () => {},
      );
      return Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedHistoryTopic = null;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.blue, width: 2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back, color: AppColors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Torna alla cronologia',
                    style: const TextStyle(
                      color: AppColors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected['topic'] ?? 'N/A',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Salvato: ${selected['date']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        _controller.text = selected['topic'] ?? '';
                        setState(() {
                          _showHistory = false;
                          _selectedHistoryTopic = null;
                        });
                      },
                      icon: const Icon(Icons.edit, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        padding: const EdgeInsets.all(10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  selected['content'] ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        const Text(
          'Cronologia Riassunti',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 30),
        if (_history.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.folder_open_outlined,
                  size: 64,
                  color: AppColors.subtitle,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Nessun riassunto salvato',
                  style: TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _history.length,
            itemBuilder: (context, index) {
              final item = _history[index];
              return Dismissible(
                key: Key(item['topic'] ?? 'item_$index'),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  setState(() {
                    _history.removeAt(index);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${item['topic']} eliminato'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedHistoryTopic = item['topic'];
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['topic'] ?? 'Senza titolo',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Salvato: ${item['date']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.subtitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward,
                          color: AppColors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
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
