import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MonApplication());
}

class MonApplication extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Météo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: PrevisionInterface(),
    );
  }
}

class PrevisionInterface extends StatefulWidget {
  @override
  _PrevisionInterfaceState createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _DonneesMeteo;

  Future<void> _RecupererDonnees() async {
    setState(() {
      _isLoading = true;
    });

    final String city = _controller.text;
    if (city.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    const String apiKey = 'd383501e4fa4b7384048d1c5f236e54a';  
    final String url = 'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=fr';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          _DonneesMeteo = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _DonneesMeteo = null;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: Ville non trouvée ou problème de requête')),
        );
      }
    } catch (e) {
      setState(() {
        _DonneesMeteo = null;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exception: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Prévisions Météo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Entrez une ville',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _RecupererDonnees,
              child: Text('Obtenir la météo'),
            ),
            SizedBox(height: 20),
            if (_isLoading) CircularProgressIndicator(),
            if (!_isLoading && _DonneesMeteo != null)
              DonneesMeteoWidget(donneesMeteo: _DonneesMeteo!),
          ],
        ),
      ),
    );
  }
}

class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  const DonneesMeteoWidget({Key? key, required this.donneesMeteo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String city = donneesMeteo['name'];
    final double temp = donneesMeteo['main']['temp'];
    final double feelsLike = donneesMeteo['main']['feels_like'];
    final int humidity = donneesMeteo['main']['humidity'];
    final double windSpeed = donneesMeteo['wind']['speed'];
    final int windDeg = donneesMeteo['wind']['deg'];
    final String description = donneesMeteo['weather'][0]['description'];
    final int pressure = donneesMeteo['main']['pressure'];
    final int visibility = donneesMeteo['visibility'] ~/ 1000; 
    final int cloudiness = donneesMeteo['clouds']['all'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ville: $city', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text('Description: $description'),
        Text('Température: $temp °C'),
        Text('Ressenti: $feelsLike °C'),
        Text('Humidité: $humidity %'),
        Text('Vitesse du vent: $windSpeed m/s'),
        Text('Direction du vent: $windDeg °'),
        Text('Pression: $pressure hPa'),
        Text('Visibilité: $visibility km'),
        Text('Nuageux: $cloudiness %'),
      ],
    );
  }
}