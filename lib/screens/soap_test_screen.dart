
import 'package:flutter/material.dart';
import '../services/soap_service.dart';

class SoapTestScreen extends StatefulWidget {
  const SoapTestScreen({super.key});

  @override
  State<SoapTestScreen> createState() => _SoapTestScreenState();
}

class _SoapTestScreenState extends State<SoapTestScreen> {
  final SoapService soapService = SoapService();

  String result = '';
  bool loading = false;

  Future<void> testerSoap() async {
    setState(() {
      loading = true;
      result = '';
    });

    try {
      final jours = await soapService.joursRestants(
        '2026-11-30',
      );

      final urgence = await soapService.niveauUrgence(
        'HIGH',
        '2026-11-30',
      );

      setState(() {
        result =
        'Jours restants : $jours\n\n'
            'Niveau d’urgence : $urgence';
      });
    } catch (e) {
      setState(() {
        result = 'Erreur SOAP : $e';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test SOAP'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: loading ? null : testerSoap,
                child: const Text('Tester SOAP'),
              ),
              const SizedBox(height: 25),
              if (loading)
                const CircularProgressIndicator(),
              Text(
                result,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
