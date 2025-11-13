import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق الطقس',
      theme: ThemeData(textTheme: GoogleFonts.tajawalTextTheme()),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _controller = TextEditingController();

  String cityName = "";
  double? temperatureC;
  String description = "";
  String iconCode = "";
  bool loading = false;
  bool isCelsius = true;

  // ضعي هنا مفتاح الـ API الخاص بك من موقع OpenWeatherMap
  final String apiKey = "7052f43205cbf128945eaad368b5909b";

  Future<void> fetchWeather(String city) async {
    setState(() {
      loading = true;
    });

    try {
      final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=ar",
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cityName = data["name"];
          temperatureC = data["main"]["temp"];
          description = data["weather"][0]["description"];
          iconCode = data["weather"][0]["icon"];
          loading = false;
        });
      } else {
        setState(() {
          loading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ لم يتم العثور على المدينة")),
        );
      }
    } catch (e) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("حدث خطأ في الاتصال بالإنترنت")),
      );
    }
  }

  // 🔹 هنا يتم اختيار الموشن المناسب حسب حالة الطقس
  Widget _getWeatherAnimation() {
    if (description.contains("مطر")) {
      return Lottie.asset('assets/animations/rain.json', width: 180);
    } else if (description.contains("سحب") || description.contains("غيوم")) {
      return Lottie.asset('assets/animations/cloud.json', width: 180);
    } else if (description.contains("شمس") || description.contains("صافي")) {
      return Lottie.asset('assets/animations/sunny.json', width: 180);
    } else {
      return Lottie.asset('assets/animations/weather.json', width: 180);
    }
  }

  double get temperatureF =>
      temperatureC != null ? (temperatureC! * 9 / 5) + 32 : 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text("تطبيق الطقس"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: Icon(
              isCelsius ? Icons.thermostat : Icons.ac_unit,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                isCelsius = !isCelsius;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              loading
                  ? const CircularProgressIndicator()
                  : (temperatureC == null)
                  ? Column(
                      children: [
                        // 🔹 موشن البداية
                        Lottie.asset(
                          'assets/animations/start.json',
                          width: 200,
                        ),
                        const Text(
                          "ابدأ بالبحث عن مدينة 🌍",
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _getWeatherAnimation(),
                        Text(
                          cityName,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          isCelsius
                              ? "${temperatureC!.toStringAsFixed(1)} °C"
                              : "${temperatureF.toStringAsFixed(1)} °F",
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
              const SizedBox(height: 40),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "🔎 اكتب اسم المدينة",
                  prefixIcon: const Icon(Icons.location_city),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () {
                      if (_controller.text.isNotEmpty) {
                        fetchWeather(_controller.text);
                      }
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
