import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';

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
  String _imageUrl = '';
  final List<Map<String, String>> _history = [];
  bool _showHistory = false;
  String? _selectedHistoryTopic;

  Future<String> _getImageUrl(String topic) async {
    try {
      // Prova con Wikipedia (priorità)
      final wikiResponse = await http.get(
        Uri.parse('https://it.wikipedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(topic)}&prop=pageimages&format=json&pithumbsize=500&redirects=1'),
      ).timeout(const Duration(seconds: 5));

      if (wikiResponse.statusCode == 200) {
        final data = json.decode(wikiResponse.body);
        final pages = data['query']['pages'] as Map;
        
        for (var page in pages.values) {
          if (page.containsKey('pageimage') && page['pageimage'] != null) {
            // Ottieni l'immagine completa da wikipedia
            final imageTitle = page['pageimage'];
            final imageResponse = await http.get(
              Uri.parse('https://it.wikipedia.org/w/api.php?action=query&titles=File:$imageTitle&prop=imageinfo&iiprop=url&format=json'),
            ).timeout(const Duration(seconds: 5));
            
            if (imageResponse.statusCode == 200) {
              final imageData = json.decode(imageResponse.body);
              final imgPages = imageData['query']['pages'] as Map;
              for (var imgPage in imgPages.values) {
                if (imgPage.containsKey('imageinfo') && imgPage['imageinfo'] != null) {
                  final url = imgPage['imageinfo'][0]['url'];
                  if (url != null) return url.toString();
                }
              }
            }
          }
          
          // Fallback su thumbnail
          if (page.containsKey('thumbnail') && page['thumbnail'] != null) {
            final source = page['thumbnail']['source'];
            if (source != null && source.toString().isNotEmpty) {
              return source.toString();
            }
          }
        }
      }

      // Se Wikipedia non funziona, prova con Unsplash
      final unsplashResponse = await http.get(
        Uri.parse('https://api.unsplash.com/search/photos?query=${Uri.encodeComponent(topic)}&client_id=BDR0Kn6m434G92ZwkCsaJQ2b3F4Tz0KlmKvppSEGvtI&per_page=1'),
      ).timeout(const Duration(seconds: 5));

      if (unsplashResponse.statusCode == 200) {
        final data = json.decode(unsplashResponse.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'] ?? '';
        }
      }
    } catch (e) {
      debugPrint('Errore nel recupero immagine: $e');
    }
    return '';
  }

  Future<String> _getWikipediaSummary(String topic) async {
    try {
      final response = await http.get(
        Uri.parse('https://it.wikipedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(topic)}&prop=extracts&explaintext=true&exsectionformat=plain&format=json&redirects=1'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final pages = data['query']['pages'] as Map;
        
        for (var page in pages.values) {
          if (page.containsKey('extract') && page['extract'] != null) {
            String extract = page['extract'].toString();
            // Limita a 2000 caratteri per una buona lunghezza ma non troppo
            if (extract.length > 2000) {
              extract = extract.substring(0, 2000) + '...';
            }
            return extract;
          }
        }
      }
    } catch (e) {
      debugPrint('Errore nel recupero riassunto da Wikipedia: $e');
    }
    return '';
  }

  Future<String> _generateDynamicSummary(String topic) async {
    // Aggiungi informazioni specifiche basate sul topic
    final topicLower = topic.toLowerCase();
    
    String intro = '';
    String origins = '';
    String applications = '';
    String impact = '';
    
    // Personalizza il contenuto in base al tipo di argomento
    if (topicLower.contains('storia') || topicLower.contains('napoleone') || topicLower.contains('roma') || topicLower.contains('egitto')) {
      intro = '''"$topic" è un argomento storico di fondamentale importanza che ha plasmato la civiltà moderna. La comprensione di questo tema è essenziale per interpretare gli eventi contemporanei e le radici culturali della nostra società.''';
      origins = '''Le origini di "$topic" risalgono a periodi antichi dove si sono sviluppati significativi cambiamenti sociali, politici e culturali. Gli studiosi hanno documentato come fattori geografici, economici e umani abbiano contribuito all'emergenza di questo fenomeno storico.''';
      applications = '''L'impatto di "$topic" si estende attraverso l'arte, la letteratura, l'architettura e la politica moderna. Le sue lezioni continuano a ribadire l'importanza della consapevolezza storica nelle decisioni contemporanee.''';
      impact = '''Oggi, "$topic" rimane un argomento di ricerca intensiva nelle università di tutto il mondo, con nuove scoperte archelogiche e interpretazioni storiografiche che continuamente arricchiscono la nostra comprensione.''';
    } else if (topicLower.contains('scienza') || topicLower.contains('fisica') || topicLower.contains('biologia') || topicLower.contains('chimica')) {
      intro = '''"$topic" rappresenta un pilastro della ricerca scientifica moderna. La sua comprensione è cruciale per affrontare le sfide contemporanee nel campo tecnologico e ambientale.''';
      origins = '''Lo sviluppo di "$topic" affonda le radici nei metodi sperimentali e nelle scoperte di ricercatori pionieri. Attraverso decadi di studi e innovazioni, la comunità scientifica ha costruito una comprensione sempre più profonda di questo campo.''';
      applications = '''"$topic" trova applicazioni pratiche in numerosi settori: dall'industria alla medicina, dall'ingegneria all'informatica. Le scoperte in questo campo hanno rivoluzionato la tecnologia contemporanea.''';
      impact = '''L'impatto scientifico di "$topic" continua a generare nuove scoperte e innovazioni. Le ricerche attuali promettono sviluppi ancora più significativi nei prossimi decenni.''';
    } else if (topicLower.contains('arte') || topicLower.contains('pittore') || topicLower.contains('scultura') || topicLower.contains('musica')) {
      intro = '''"$topic" è un'espressione fondamentale della creatività umana. Attraverso questo campo, artisti e creativi hanno comunicato emozioni, idee e visioni del mondo.''';
      origins = '''Le origini artistiche di "$topic" risalgono a tradizioni antiche che hanno evoluto nel tempo, adattandosi ai contesti culturali e storici. Ogni era ha aggiunto contributi unici a questo straordinario legacy.''';
      applications = '''Nel contemporaneo, "$topic" continua a evolversi con nuove tecnologie, media e forme di espressione. Gli artisti moderni reinterpretano costantemente i principi classici in chiave contemporanea.''';
      impact = '''"$topic" ha profondamente influenzato la società, la cultura popolare e l'identità collettiva. Il suo valore rimane inestimabile nel definire chi siamo come civiltà.''';
    } else if (topicLower.contains('tecnologia') || topicLower.contains('informatica') || topicLower.contains('programma') || topicLower.contains('software')) {
      intro = '''"$topic" è il motore della trasformazione digitale contemporanea. La sua importanza crescente riflette il ruolo centrale della tecnologia nella società moderna.''';
      origins = '''Lo sviluppo di "$topic" è nato dalla necessità di risolvere problemi complessi e migliorare l'efficienza. Nel corso dei decenni, ha subito innovazioni costanti e radicali cambiamenti.''';
      applications = '''Le applicazioni di "$topic" sono ubiquitarie: dalle comunicazioni personali alla medicina, dall'industria all'intrattenimento. La sua versatilità lo rende indispensabile nel XXI secolo.''';
      impact = '''"$topic" continua a trasformare il modo in cui lavoriamo, comunichiamo e viviamo. Le future innovazioni promettono cambiamenti ancora più profondi nella società umana.''';
    } else {
      intro = '''"$topic" rappresenta un argomento di significativa importanza nel panorama contemporaneo e merita un'analisi approfondita per comprenderne tutti gli aspetti.''';
      origins = '''Le origini di "$topic" affondano le radici in vari fattori socio-economici, culturali e storici che hanno converso nel creare questo fenomeno. L'analisi storica rivela contributi da molteplici discipline e prospettive.''';
      applications = '''Le manifestazioni pratiche di "$topic" si osservano in numerosi ambiti: economia, società, tecnologia e ambiente. Ogni settore sperimenta impatti specifici e opportunità uniche.''';
      impact = '''"$topic" continua ad evolvere e a generare interesse scientifico e pubblico. La sua comprensione è fondamentale per navigare le complessità dei tempi moderni.''';
    }
    
    String generatedSummary = '''RIASSUNTO ANALISI: "$topic"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. DEFINIZIONE E CONCETTO FONDAMENTALE
$intro

2. ORIGINI STORICHE E RADICI CULTURALI
$origins

3. EVOLUZIONE E SVILUPPI SIGNIFICATIVI
Nel corso dei decenni, "$topic" ha subito trasformazioni sostanziali e spesso dirompenti. Le fasi evolutive principali includono periodi di crescita accelerata, momenti di consolidamento istituzionale, e fasi di innovazione metodologica. Ogni transizione rappresenta una risposta alle mutevoli condizioni esterne.

4. DIMENSIONI TEORICHE E CONCETTUALI
La comprensione teorica di "$topic" si articola attraverso molteplici framework interpretattivi e approcci metodologici. Scuole di pensiero diverse offrono prospettive complementari e talvolta contrastanti, arricchendo il dibattito e promuovendo una visione più completa del tema.

5. APPLICAZIONI PRATICHE E IMPATTI CONCRETI
$applications

6. ATTORI CHIAVE E STAKEHOLDER PRINCIPALI
Molteplici soggetti interagiscono nell'ecosistema di "$topic": ricercatori, professionisti, organizzazioni, policymaker e cittadini. Ogni attore contribuisce con prospettive uniche e risorse differenziate, generando processi decisionali complessi.

7. SFIDE CONTEMPORANEE
Nel presente, "$topic" si confronta con sfide emergenti: complessità crescente, interconnessioni globali, risorse limitate e pressioni normative. Affrontare questi ostacoli richiede innovazione continua e collaborazione trasversale.

8. TENDENZE FUTURE E SCENARI POSSIBILI
Le previsioni riguardanti "$topic" indicano molteplici traiettorie possibili. Gli scenari variano da sviluppi progressivi a trasformazioni radicali, dipendendo da variabili sociali, tecnologiche e ambientali.

9. PROSPETTIVE EMERGENTI E CONTROVERSIE
Dibattiti significativi caratterizzano la comunità che studia "$topic". Divergenze emergono su definizioni, metodologie e conclusioni. Questi disaccordi costruttivi spingono il campo verso maggiore consapevolezza.

10. CONCLUSIONI E RIFLESSIONI FINALI
$impact L'impegno continuo nella ricerca, nel dialogo interdisciplinare e nella riflessione critica rappresenta il percorso più promettente per approfondire questa tematica cruciale.''';
    
    // Aggiungi anche Wikipedia
    String wikiSummary = await _getWikipediaSummary(topic);
    
    if (wikiSummary.isNotEmpty) {
      return '''$generatedSummary

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📚 INFORMAZIONI DA WIKIPEDIA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$wikiSummary''';
    }
    
    return generatedSummary;
  }

  Future<void> _generateSummary() async {
    final topic = _controller.text.trim();
    if (topic.isEmpty) return;

    setState(() {
      _loading = true;
      _currentTopic = topic;
    });

    // Simulating API call
    await Future.delayed(const Duration(seconds: 1));

    // Recupera l'immagine da Wikipedia
    final imageUrl = await _getImageUrl(topic);

    // Genera riassunto dinamico e pertinente all'argomento
    String result = await _generateDynamicSummary(topic);

    setState(() {
      _summary = result;
      _imageUrl = imageUrl;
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
                // Immagine dell'argomento da Wikipedia
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.grey[200],
                  ),
                  child: _imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            _imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.blue.withOpacity(0.1), AppColors.blue.withOpacity(0.05)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lightbulb_outline_rounded,
                                      size: 80,
                                      color: AppColors.blue,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Riassunto: $_currentTopic',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.blue.withOpacity(0.1), AppColors.blue.withOpacity(0.05)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 50,
                                height: 50,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.blue),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Caricamento immagine...',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.subtitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 20),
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

        const SizedBox(height: 20),

        // Integration Grid (Wikipedia only after search)
        if (_summary.isNotEmpty)
          Column(
            children: [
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
                        'https://it.wikipedia.org/wiki/${Uri.encodeComponent(_currentTopic)}',
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
