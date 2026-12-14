import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_service.dart';
import 'astro_logic.dart';
import 'storage_service.dart';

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

  bool _mostrarResultado = false;
  bool _desbloqueado = false;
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
            // MENÚ MODULAR DE FASES
            Row(
              children: [
                _moduloChip("❤️ Amor", activo: true),
                const SizedBox(width: 8),
                _moduloChip("✋ Palma (Pronto)", activo: false),
                const SizedBox(width: 8),
                _moduloChip("✨ Lunares (Pronto)", activo: false),
              ],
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
              onPressed: () {
                setState(() {
                  _mostrarResultado = true;
                  _desbloqueado = false;
                });
              },
              child: const Text("🔮 Analizar en ZodIAx", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),

            // TARJETA DE RESULTADO + ANUNCIO RECOMPENSADO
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
                    const Text("🔥 Compatibilidad: 87%", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text("Tienen una atracción magnética inmediata, pero chocan cuando ambos intentan tener el control."),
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
                                // Guarda automáticamente en la memoria local del celular
                                await StorageService.guardarLectura({
                                  'pareja': '${_nombre1Ctrl.text.isEmpty ? "Tú" : _nombre1Ctrl.text} & ${_nombre2Ctrl.text.isEmpty ? "Crush" : _nombre2Ctrl.text}',
                                  'signos': '$signo1 + $signo2',
                                  'porcentaje': '87%',
                                });
                                _cargarHistorial();
                              },
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      const Text("🚩 Red Flags ocultas:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      const Text("Eviten discutir por orgullo; uno de los dos suele guardar silencio en lugar de expresar lo que siente."),
                      const SizedBox(height: 12),
                      const Text("💡 Consejo del destino:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                      const Text("La clave para que funcionen a largo plazo es la comunicación directa sin suposiciones."),
                    ]
                  ],
                ),
              ),
            ],

            // HISTORIAL GUARDADO EN EL CELULAR (SIN INTERNET NI SUPABASE)
            if (_historialLocal.isNotEmpty) ...[
              const SizedBox(height: 30),
              const Text("📜 Tus lecturas guardadas en este celular",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70)),
              const SizedBox(height: 10),
              ..._historialLocal.map((item) => Card(
                    color: const Color(0xFF1D1538),
                    child: ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                      title: Text(item['pareja'] ?? ''),
                      subtitle: Text(item['signos'] ?? ''),
                      trailing: Text(item['porcentaje'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                    ),
                  )),
            ]
          ],
        ),
      ),
    );
  }

  Widget _moduloChip(String texto, {required bool activo}) {
    return Chip(
      label: Text(texto, style: TextStyle(fontSize: 12, color: activo ? Colors.white : Colors.grey)),
      backgroundColor: activo ? const Color(0xFF7B2CBF) : const Color(0xFF1D1538),
    );
  }
}
