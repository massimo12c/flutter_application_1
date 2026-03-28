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
      // Prova prima con Unsplash API (pubblica e senza autenticazione)
      final unsplashResponse = await http.get(
        Uri.parse('https://api.unsplash.com/search/photos?query=${Uri.encodeComponent(topic)}&client_id=BDR0Kn6m434G92ZwkCsaJQ2b3F4Tz0KlmKvppSEGvtI&per_page=1'),
      ).timeout(const Duration(seconds: 5));

      if (unsplashResponse.statusCode == 200) {
        final data = json.decode(unsplashResponse.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'] ?? '';
        }
      }

      // Se Unsplash non funziona, prova con Wikipedia
      final wikiResponse = await http.get(
        Uri.parse('https://en.wikipedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(topic)}&prop=pageimages&format=json&pithumbsize=500&redirects=1'),
      ).timeout(const Duration(seconds: 5));

      if (wikiResponse.statusCode == 200) {
        final data = json.decode(wikiResponse.body);
        final pages = data['query']['pages'] as Map;
        
        for (var page in pages.values) {
          if (page.containsKey('thumbnail') && page['thumbnail'] != null) {
            final source = page['thumbnail']['source'];
            if (source != null && source.toString().isNotEmpty) {
              return source.toString();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Errore nel recupero immagine: $e');
    }
    return '';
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

    String result = '''RIASSUNTO COMPLETO: "$topic"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. DEFINIZIONE E CONCETTO FONDAMENTALE
"$topic" rappresenta un argomento di rilevanza strategica nel panorama contemporaneo. La sua importanza emerge chiaramente dall'aumentata attenzione dedicata a livello accademico, istituzionale e nel dibattito pubblico. Una corretta comprensione richiede l'integrazione di múltipli approcci disciplinari che spaziano dalle scienze sociali alle discipline umane, dalle analisi quantitative agli studi qualitattivi. Questo tema incrocia diversi settori della conoscenza e rappresenta una sfida per gli specialisti di ogni campo disciplinare.

2. ORIGINI STORICHE E RADICI CULTURALI
Le basi storiche di "$topic" trovano origine in contesti socio-economici complessi che si sono sviluppati nel corso di secoli. Fattori culturali, politici ed economici hanno convergito nel creare le circostanze favorevoli all'emergenza di questo fenomeno. L'analisi storica rivela come diversi attori sociali, istituzioni e movimenti culturali abbiano contribuito a plasmare la configurazione attuale del tema. Comprendere le origini consente di apprezzare meglio le dinamiche contemporanee e i percorsi alternativi che potrebbero emergere.

3. EVOLUZIONE E SVILUPPI SIGNIFICATIVI
Nel corso dei decenni, "$topic" ha subito trasformazioni sostanziali e spesso dirompenti. Le fasi evolutive principali includono periodi di crescita dirompente, momenti di consolidamento istituzionale, e fasi di innovazione metodologica. Ogni transizione rappresenta una risposta alle mutevoli condizioni esterne e all'interno del campo stesso, riflettendo adattamenti a nuove esigenze sociali. Gli esperti identificano diverse ondate di sviluppo, ciascuna caratterizzata da proprie peculiarità e implicazioni.

4. DIMENSIONI TEORICHE E CONCETTUALI
La comprensione teorica di "$topic" si articola attraverso molteplici framework interpretattivi e approcci metodologici. Scuole di pensiero diverse offrono prospettive complementari e talvolta contrastanti, arricchendo il dibattito accademico e professionale. Le strutture concettuali emergenti forniscono strumenti analitici sofisticati per esaminare fenomeni complessi e multisfaccettati. Queste teorie non sono meramente astratte, ma hanno conseguenze concrete sul modo in cui interpretiamo e affrontiamo i problemi legati a "$topic".

5. APPLICAZIONI PRATICHE E IMPATTI CONCRETI
Le manifestazioni pratiche di "$topic" si osservano in numerosi ambiti contemporanei: economia, tecnologia, società, ambiente e governance internazionale. Ogni settore sperimenta effetti specifici che richiedono analisi dedicate e soluzioni personalizzate. Le applicazioni concrete dimostrano come la teoria si traduca in conseguenze reali per individui, comunità e sistemi più ampi, generando sia opportunità che sfide.

6. ATTORI CHIAVE E STAKEHOLDER PRINCIPALI
Molteplici soggetti interagiscono all'interno dell'ecosistema complesso di "$topic": ricercatori universitari, professionisti specializzati, policymaker, organizzazioni non governative, cittadinanza organizzata e imprese multinazionali. Ogni attore porta prospettive distinte, interessi specifici e risorse differenziate al tavolo. La dinamica tra questi soggetti genera processi decisionali complessi, spesso caratterizzati da conflitti e negoziazioni difficili che richiedono capacità di mediazione sofisticate.

7. SFIDE CONTEMPORANEE
Nel presente, "$topic" si confronta con sfide multiformi e in costante evoluzione: complessità crescente, interconnessioni globali inaspettate, scarsità di risorse, pressioni normative stringenti e resistenze al cambiamento. Affrontare questi ostacoli richiede innovazione metodologica continua, collaborazione trasversale tra discipline diverse, e genuina volontà politica di affrontare equilibri difficili e trade-off etici.

8. TENDENZE FUTURE E SCENARI POSSIBILI
Le previsioni riguardanti "$topic" indicano molteplici traiettorie evolutive possibili. Scenario ottimistico: sviluppi progressivi verso maggiore sostenibilità, equità e inclusione. Scenario conservatore: persistenza dello status quo con adattamenti incrementali e minimi. Scenario disruptivo: trasformazioni radicali dovute a shock esogeni, innovazioni tecnologiche o rivolgimenti sociali.

9. PROSPETTIVE EMERGENTI E CONTROVERSIE
Dibattiti accesi e spesso aspri caratterizzano la comunità di esperti e professionisti intorno a "$topic". Divergenze significative emergono su questioni cruciali come: definizioni operative precise, metodologie di misurazione affidabili, interpretazioni di dati e conclusioni derivate. I disaccordi, se gestiti costruttivamente attraverso dialogo genuino, possono spingere il campo verso maggiore consapevolezza e rigore metodologico.

10. CONCLUSIONI E RIFLESSIONI FINALI
"$topic" rimane un ambito di studio e pratica di straordinaria centralità strategica per il presente e il futuro. La sua comprensione profonda è assolutamente fondamentale per navigare adeguatamente le complessità del XXI secolo. L'impegno continuo nel dialogo interdisciplinare, nella ricerca rigorosa e innovativa, e nella riflessione critica rappresenta il percorso più promettente e responsabile per approfondire ulteriormente questa tematica cruciale e affrontarne le sfide emergenti.''';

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
