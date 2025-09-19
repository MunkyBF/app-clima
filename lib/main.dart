import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ClimaApp());
}

class ClimaApp extends StatelessWidget {
  const ClimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClimaApp - Miguel Franco',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        cardColor: Colors.grey[900],
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[850],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIconColor: Colors.white70,
        ),
      ),
      home: const ClimaHomePage(),
    );
  }
}

class ClimaHomePage extends StatefulWidget {
  const ClimaHomePage({super.key});

  @override
  State<ClimaHomePage> createState() => _ClimaHomePageState();
}

class _ClimaHomePageState extends State<ClimaHomePage> {
  final TextEditingController _controller = TextEditingController();
  // CAMBIO 1: Se usa un Mapa para separar el nombre a mostrar del nombre para la API
  String?
  _selectedCityKey; // Esta variable guardará la clave seleccionada (ej. "Ciudad de México")

  final Map<String, String> _cities = {
    'Ciudad de México': 'Mexico City',
    'Guadalajara': 'Guadalajara',
    'Monterrey': 'Monterrey',
    'Puebla': 'Puebla',
    'Toluca': 'Toluca',
    'Cancún': 'Cancun',
    'Mérida': 'Merida',
    'Tijuana': 'Tijuana',
    'Querétaro': 'Querétaro',
    'León': 'Leon',
  };

  Map<String, dynamic>? _weatherData;

  Future<void> fetchWeather(String city) async {
    if (city.isEmpty) return;

    // CAMBIO 2: Se añade el parámetro &lang=es para obtener la descripción en español
    final url = Uri.parse('https://wttr.in/$city?format=j1&lang=es');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      // Se usa utf8.decode para asegurar la correcta visualización de acentos y 'ñ'
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      setState(() {
        final nearestArea = data['nearest_area'][0];
        final region = nearestArea['region'][0]['value'];
        final country = nearestArea['country'][0]['value'];
        _weatherData = data['current_condition'][0];

        // La descripción ahora vendrá en español desde la API
        final weatherDesc = _weatherData!['lang_es'][0]['value'];
        _weatherData!['weatherDesc'] = weatherDesc;

        _weatherData!['cityName'] =
            "${nearestArea['areaName'][0]['value']}, $region, $country";
      });
    } else {
      setState(() {
        _weatherData = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo encontrar la ciudad. Intenta de nuevo.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String getWeatherIcon(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains("lluvia") || condition.contains("llovizna"))
      return "🌧️";
    if (condition.contains("nublado") || condition.contains("cubierto"))
      return "☁️";
    if (condition.contains("soleado") || condition.contains("despejado"))
      return "☀️";
    if (condition.contains("nieve")) return "❄️";
    if (condition.contains("niebla") || condition.contains("neblina"))
      return "🌫️";
    if (condition.contains("tormenta")) return "🌩️";
    return "🌡️";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ClimaApp 🌦️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.grey[900],
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Buscar ciudad...',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (value) {
                fetchWeather(value);
                setState(() => _selectedCityKey = null);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCityKey,
              isExpanded: true,
              dropdownColor: Colors.grey[900],
              decoration: const InputDecoration(
                hintText: 'O selecciona una ciudad',
                prefixIcon: Icon(Icons.location_city_outlined),
              ),
              // CAMBIO 3: Se usan las claves del mapa para los ítems del dropdown
              items: _cities.keys.map((String key) {
                return DropdownMenuItem<String>(
                  value: key,
                  child: Text(key, style: const TextStyle(color: Colors.white)),
                );
              }).toList(),
              onChanged: (String? newKey) {
                setState(() => _selectedCityKey = newKey);
                if (newKey != null) {
                  // Se busca el valor asociado a la clave para hacer la petición a la API
                  final cityForApi = _cities[newKey]!;
                  fetchWeather(cityForApi);
                  _controller.clear();
                }
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _weatherData == null
                  ? const Center(
                      child: Text(
                        'Busca o selecciona una ciudad para ver su clima',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : WeatherCard(
                      weatherData: _weatherData!,
                      getWeatherIcon: getWeatherIcon,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherCard extends StatelessWidget {
  final Map<String, dynamic> weatherData;
  final String Function(String) getWeatherIcon;

  const WeatherCard({
    super.key,
    required this.weatherData,
    required this.getWeatherIcon,
  });

  @override
  Widget build(BuildContext context) {
    // Se usa la descripción en español que preparamos en 'fetchWeather'
    final description = weatherData['weatherDesc'] ?? 'No disponible';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weatherData['cityName'] ?? 'Ciudad',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Text(
              getWeatherIcon(description),
              style: const TextStyle(fontSize: 64),
            ),
            const SizedBox(height: 12),
            Text(
              '${weatherData["temp_C"]}°C',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description, // Mostrar la descripción en español
              style: const TextStyle(fontSize: 20, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                _InfoChip(
                  icon: Icons.water_drop_outlined,
                  label: 'Humedad',
                  value: '${weatherData["humidity"]}%',
                ),
                _InfoChip(
                  icon: Icons.thermostat_outlined,
                  label: 'Sensación',
                  value: '${weatherData["FeelsLikeC"]}°C',
                ),
                _InfoChip(
                  icon: Icons.air_outlined,
                  label: 'Viento',
                  value: '${weatherData["windspeedKmph"]} km/h',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, color: Colors.white70, size: 18),
      backgroundColor: Colors.grey[850],
      label: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
