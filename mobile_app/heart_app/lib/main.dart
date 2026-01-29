import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(MaterialApp(
  debugShowCheckedModeBanner: false,
  title: 'Heart IA',
  // TEMA PASTEL Y MODERNO (Corregido para tu versión)
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4DB6AC), // Verde Teal Pastel
      primary: const Color(0xFF26A69A),
      secondary: const Color(0xFFFFAB91),
      surface: const Color(0xFFF5F7FA),
      background: const Color(0xFFF5F7FA),
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    // ELIMINAMOS cardTheme AQUÍ PARA EVITAR EL ERROR DE TU VERSIÓN
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4DB6AC), width: 2),
      ),
      labelStyle: const TextStyle(color: Color(0xFF546E7A)),
      prefixIconColor: const Color(0xFF4DB6AC),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF26A69A),
        foregroundColor: Colors.white,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  ),
  home: const MainScreen(),
));

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = [
    const PredictionPage(),
    const HistoryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        elevation: 10,
        indicatorColor: const Color(0xFFB2DFDB),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart, color: Color(0xFF00695C)),
            label: 'Diagnóstico',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Color(0xFF00695C)),
            label: 'Historial',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA 1: PREDICCIÓN
// ==========================================
class PredictionPage extends StatefulWidget {
  const PredictionPage({super.key});
  @override
  _PredictionPageState createState() => _PredictionPageState();
}

class _PredictionPageState extends State<PredictionPage> {
  // CONFIRMA TU IP AQUÍ (Si estás usando celular físico)
  final String baseUrl = "http://192.168.1.33:5000"; 

  final _formKey = GlobalKey<FormState>();
  
  final ageCtrl = TextEditingController();
  final bpCtrl = TextEditingController(); 
  final cholCtrl = TextEditingController(); 
  final maxHrCtrl = TextEditingController(); 
  final stDepressionCtrl = TextEditingController();

  int sex = 1; 
  int chestPainType = 4;
  int fbsOver120 = 0;
  int ekgResults = 2;
  int exerciseAngina = 0;
  int slopeOfST = 2;
  int numberOfVessels = 0;
  int thallium = 3;

  String _resultado = "";
  bool _isLoading = false;

  Future<void> predecir() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    FocusScope.of(context).unfocus();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "age": int.parse(ageCtrl.text),
          "sex": sex,
          "chest_pain_type": chestPainType,
          "bp": int.parse(bpCtrl.text),
          "cholesterol": int.parse(cholCtrl.text),
          "fbs_over_120": fbsOver120,
          "ekg_results": ekgResults,
          "max_hr": int.parse(maxHrCtrl.text),
          "exercise_angina": exerciseAngina,
          "st_depression": double.parse(stDepressionCtrl.text),
          "slope_of_st": slopeOfST,
          "number_of_vessels_fluro": numberOfVessels,
          "thallium": thallium
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultado = data['prediccion'];
        });
        _mostrarResultadoDialog(_resultado);
      } else {
        throw Exception("Error del servidor: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error de conexión: $e"),
          backgroundColor: Colors.redAccent,
        )
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _mostrarResultadoDialog(String resultado) {
    bool esRiesgo = resultado == "Presencia";
    Color color = esRiesgo ? const Color(0xFFFFAB91) : const Color(0xFFA5D6A7);
    Color textoColor = esRiesgo ? const Color(0xFFD84315) : const Color(0xFF2E7D32);
    IconData icono = esRiesgo ? Icons.warning_amber_rounded : Icons.check_circle_outline;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 60, color: textoColor),
            const SizedBox(height: 15),
            Text(esRiesgo ? "Riesgo Detectado" : "Bajo Riesgo", 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textoColor)),
            const SizedBox(height: 10),
            Text("El análisis sugiere: $resultado de enfermedad cardíaca.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: textoColor),
                child: const Text("Entendido"),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Diagnóstico Cardíaco", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Datos del Paciente", 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF37474F))),
            const SizedBox(height: 15),
            
            // Aquí usamos un Container con decoración manual para evitar problemas de CardTheme
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0,2))],
              ),
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildSectionTitle("Información Básica"),
                    Row(children: [
                      Expanded(child: _buildNumberInput(ageCtrl, "Edad", Icons.calendar_today)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildDropdown(sex, "Sexo", 
                        const [DropdownMenuItem(value: 1, child: Text("Masculino")), DropdownMenuItem(value: 0, child: Text("Femenino"))],
                        (v) => setState(() => sex = v!))),
                    ]),
                    const SizedBox(height: 10),
                    
                    _buildSectionTitle("Signos Vitales"),
                    _buildNumberInput(bpCtrl, "Presión Arterial", Icons.speed),
                    const SizedBox(height: 10),
                    _buildNumberInput(cholCtrl, "Colesterol", Icons.bloodtype),
                    const SizedBox(height: 10),
                    _buildNumberInput(maxHrCtrl, "Frecuencia Cardíaca Máx", Icons.monitor_heart),
                    const SizedBox(height: 10),

                    _buildSectionTitle("Datos Clínicos"),
                    _buildDropdown(chestPainType, "Tipo de Dolor (1-4)", 
                      [1,2,3,4].map((e) => DropdownMenuItem(value: e, child: Text("Tipo $e"))).toList(),
                      (v) => setState(() => chestPainType = v!)),
                    const SizedBox(height: 10),
                    
                    Row(children: [
                       Expanded(child: _buildNumberInput(stDepressionCtrl, "Depresión ST", Icons.graphic_eq)),
                       const SizedBox(width: 10),
                       Expanded(child: _buildDropdown(thallium, "Thallium",
                        [3,6,7].map((e) => DropdownMenuItem(value: e, child: Text("Nivel $e"))).toList(),
                        (v) => setState(() => thallium = v!))),
                    ]),
                    
                    const SizedBox(height: 10),
                    ExpansionTile(
                      title: const Text("Campos adicionales", style: TextStyle(fontSize: 14)),
                      children: [
                         _buildDropdown(fbsOver120, "Azúcar > 120", 
                          const [DropdownMenuItem(value: 1, child: Text("Sí")), DropdownMenuItem(value: 0, child: Text("No"))],
                          (v) => setState(() => fbsOver120 = v!)),
                         _buildDropdown(ekgResults, "Resultados EKG", 
                          [0,1,2].map((e) => DropdownMenuItem(value: e, child: Text("Res $e"))).toList(), 
                          (v) => setState(() => ekgResults = v!)),
                         _buildDropdown(exerciseAngina, "Angina x Ejercicio", 
                          const [DropdownMenuItem(value: 1, child: Text("Sí")), DropdownMenuItem(value: 0, child: Text("No"))], 
                          (v) => setState(() => exerciseAngina = v!)),
                         _buildDropdown(slopeOfST, "Pendiente ST", 
                          [1,2,3].map((e) => DropdownMenuItem(value: e, child: Text("P $e"))).toList(), 
                          (v) => setState(() => slopeOfST = v!)),
                         _buildDropdown(numberOfVessels, "Vasos Fluoroscopía", 
                          [0,1,2,3].map((e) => DropdownMenuItem(value: e, child: Text("$e Vasos"))).toList(), 
                          (v) => setState(() => numberOfVessels = v!)),
                      ],
                    ),

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : predecir, 
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("ANALIZAR DATOS AHORA"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title, style: TextStyle(color: Colors.teal.shade300, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _buildNumberInput(TextEditingController ctrl, String label, IconData icon) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
      validator: (v) => v!.isEmpty ? "Requerido" : null,
    );
  }

  Widget _buildDropdown<T>(T value, String label, List<DropdownMenuItem<T>> items, ValueChanged<T?> onChanged) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
      items: items,
      onChanged: onChanged,
    );
  }
}

// ==========================================
// PANTALLA 2: HISTORIAL
// ==========================================
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  // CONFIRMA TU IP TAMBIÉN AQUÍ
  final String baseUrl = "http://192.168.1.33:5000"; 
  List _historial = [];
  bool _isLoading = true;
  String _error = "";

  @override
  void initState() {
    super.initState();
    obtenerHistorial();
  }

  Future<void> obtenerHistorial() async {
    setState(() { _isLoading = true; _error = ""; });
    try {
      final response = await http.get(Uri.parse('$baseUrl/history'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        setState(() {
          _historial = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception("Error ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = "No se pudo conectar.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Historial Médico", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.teal),
            onPressed: obtenerHistorial,
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _error.isNotEmpty 
          ? Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 50, color: Colors.grey),
                const SizedBox(height: 10),
                Text(_error, style: const TextStyle(color: Colors.grey)),
                TextButton(onPressed: obtenerHistorial, child: const Text("Reintentar"))
              ],
            ))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _historial.length,
              itemBuilder: (context, index) {
                final item = _historial[index];
                bool esRiesgo = item['resultado'] == "Presencia";
                
                // USAMOS Card DIRECTAMENTE CON ESTILO LOCAL
                return Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: esRiesgo ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        esRiesgo ? Icons.warning_amber : Icons.favorite,
                        color: esRiesgo ? Colors.redAccent : Colors.green,
                      ),
                    ),
                    title: Text(item['resultado'], 
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16,
                        color: esRiesgo ? Colors.red.shade700 : Colors.green.shade800
                      )),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text("Fecha: ${item['fecha']}", style: TextStyle(color: Colors.grey.shade600)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}