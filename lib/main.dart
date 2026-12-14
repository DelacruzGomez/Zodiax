import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'astro_logic.dart';
import 'ad_service.dart';
import 'storage_service.dart';
import 'ai_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const ZodIAxApp());
}

class ZodIAxApp extends StatelessWidget {
  const ZodIAxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZodIAx',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0A1E),
        primaryColor: const Color(0xFF9D4EDD),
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
  final AdService _adService = AdService();
  final TextEditingController _nombre1Ctrl = TextEditingController();
  final TextEditingController _nombre2Ctrl = TextEditingController();
  DateTime _fecha1 = DateTime(1998, 5, 15);
  DateTime _fecha2 = DateTime(1999, 10, 20);

  bool _cargandoIA = false;
  bool _mostrarResultado = false;
  bool _desbloqueado = false;

  int _porcentajeIA = 0;
  String _resumenIA = "";
  String _redFlagsIA = "";
  String _consejoIA = "";

  List<Map<String, dynamic>> _historialLocal = [];

  @override
  void initState() {
    super.initState();
    _adService.cargarAnuncioRecompensado();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    final datos = await StorageService.obtenerHistorial();
    setState(() => _historialLocal = datos);
  }

  Future<void> _ejecutarAnalisisIA(String signo1, String signo2) async {
    setState(() {
      _cargandoIA = true;
      _mostrarResultado = false;
      _desbloqueado = false;
    });

    try {
      final resultado = await AIService.analizarCompatibilidad(
        nombre1: _nombre1Ctrl.text.isEmpty ? "Persona 1" : _nombre1Ctrl.text,
        signo1: signo1,
        fecha1: "${_fecha1.day}/${_fecha1.month}/${_fecha1.year}",
        nombre2: _nombre2Ctrl.text.isEmpty ? "Persona 2" : _nombre2Ctrl.text,
        signo2: signo2,
        fecha2: "${_fecha2.day}/${_fecha2.month}/${_fecha2.year}",
      );

      setState(() {
        _porcentajeIA = resultado['porcentaje'] ?? 75;
        _resumenIA = resultado['resumen'] ?? "";
        _redFlagsIA = resultado['red_flags'] ?? "";
        _consejoIA = resultado['consejo'] ?? "";
        _mostrarResultado = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al consultar los astros. Revisa tu internet o API Key.")),
        );
      }
    } finally {
      setState(() => _cargandoIA = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String signo1 = AstroLogic.obtenerSigno(_fecha1);
    String signo2 = AstroLogic.obtenerSigno(_fecha2);

    return Scaffold(
      appBar: AppBar(
        title: const Text("✨ ZodIAx", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // MENÚ MODULAR DESLIZABLE (Soluciona el desbordamiento amarillo)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _moduloChip("❤️ Amor", activo: true),
                  const SizedBox(width: 8),
                  _moduloChip("✋ Palma (Pronto)", activo: false),
                  const SizedBox(width: 8),
                  _moduloChip("✨ Lunares (Pronto)", activo: false),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text("Compatibilidad Astral con IA",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _nombre1Ctrl,
              decoration: const InputDecoration(
                labelText: "Tu nombre",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.cake),
              label: Text("Tu fecha: ${_fecha1.day}/${_fecha1.month}/${_fecha1.year} ($signo1)"),
              onPressed: () async {
                final f = await showDatePicker(
                  context: context,
                  initialDate: _fecha1,
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );
                if (f != null) setState(() => _fecha1 = f);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nombre2Ctrl,
              decoration: const InputDecoration(
                labelText: "Nombre de tu pareja o crush",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.favorite),
              label: Text("Su fecha: ${_fecha2.day}/${_fecha2.month}/${_fecha2.year} ($signo2)"),
              onPressed: () async {
                final f = await showDatePicker(
                  context: context,
                  initialDate: _fecha2,
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );
                if (f != null) setState(() => _fecha2 = f);
              },
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9D4EDD),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _cargandoIA ? null : () => _ejecutarAnalisisIA(signo1, signo2),
              child: _cargandoIA
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text("🔮 Analizar en ZodIAx", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),

            // TARJETA DE RESULTADO REAL DE GEMINI + ANUNCIO RECOMPENSADO
            if (_mostrarResultado) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1538),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purpleAccent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("$signo1 + $signo2", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text("🔥 Compatibilidad: $_porcentajeIA%",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_resumenIA),
                    const Divider(height: 24),

                    if (!_desbloqueado) ...[
                      const Text("🚩 Red Flags ocultas: [Bloqueado]", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 6),
                      const Text("💡 Consejo del destino: [Bloqueado]", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700]),
                          icon: const Icon(Icons.play_circle_fill, color: Colors.black),
                          label: const Text("Ver video corto para desbloquear gratis",
                              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            _adService.mostrarAnuncio(
                              onRecompensaObtenida: () async {
                                setState(() => _desbloqueado = true);
                                await StorageService.guardarLectura({
                                  'pareja': '${_nombre1Ctrl.text.isEmpty ? "Tú" : _nombre1Ctrl.text} & ${_nombre2Ctrl.text.isEmpty ? "Crush" : _nombre2Ctrl.text}',
                                  'signos': '$signo1 + $signo2',
                                  'porcentaje': '$_porcentajeIA%',
                                  'resumen': _resumenIA,
                                  'red_flags': _redFlagsIA,
                                  'consejo': _consejoIA,
                                });
                                _cargarHistorial();
                              },
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      const Text("🚩 Red Flags ocultas:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      Text(_redFlagsIA),
                      const SizedBox(height: 12),
                      const Text("💡 Consejo del destino:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                      Text(_consejoIA),
],
                  ],
                ),
              ),
            ],

            // HISTORIAL GUARDADO EN EL CELULAR
            if (_historialLocal.isNotEmpty) ...[
              const SizedBox(height: 30),
              const Text(
                "📜 Tus lecturas guardadas en este celular",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 10),
              ..._historialLocal.map(
                (item) => Card(
                  color: const Color(0xFF1D1538),
                  child: ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                    title: Text(item['pareja'] ?? ''),
                    subtitle: Text(item['signos'] ?? ''),
                    trailing: Text(
                      item['porcentaje'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _moduloChip(String texto, {required bool activo}) {
    return Chip(
      label: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          color: activo ? Colors.white : Colors.grey,
        ),
      ),
      backgroundColor: activo ? const Color(0xFF7B2CBF) : const Color(0xFF1D1538),
    );
  }
}