
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class SoapService {
  static const String soapUrl =
      'http://localhost:8082/TaskFlowSOAP';

  static const String soapNamespace =
      'http://taskflow.com/soap';

  // ==========================================
  // APPEL SOAP GENERIQUE
  // ==========================================

  Future<String> callSoap(
      String operation,
      Map<String, String> parameters,
      ) async {
    try {
      // Vérification des paramètres
      for (final entry in parameters.entries) {
        if (entry.value.trim().isEmpty) {
          throw Exception(
            'Le paramètre ${entry.key} est vide.',
          );
        }
      }

      // Construction des paramètres XML
      final parameterXml = parameters.entries.map((entry) {
        return '<${entry.key}>'
            '${_escapeXml(entry.value.trim())}'
            '</${entry.key}>';
      }).join();

      // Construction de l'enveloppe SOAP
      final envelope = '''
<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope
    xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"
    xmlns:tns="$soapNamespace">
    <soap:Header/>
    <soap:Body>
        <tns:$operation>
            $parameterXml
        </tns:$operation>
    </soap:Body>
</soap:Envelope>
''';

      // Affichage pour diagnostic
      print('========== SOAP REQUEST ==========');
      print('OPERATION: $operation');
      print('PARAMETERS: $parameters');
      print(envelope);
      print('==================================');

      // Envoi de la requête
      final response = await http
          .post(
        Uri.parse(soapUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': '""',
        },
        body: envelope,
      )
          .timeout(const Duration(seconds: 20));

      print('========== SOAP RESPONSE ==========');
      print('STATUS: ${response.statusCode}');
      print(response.body);
      print('===================================');

      if (response.statusCode != 200) {
        throw Exception(
          'Erreur HTTP ${response.statusCode}: ${response.body}',
        );
      }

      // Analyse de la réponse XML
      final document = XmlDocument.parse(response.body);

      // Recherche d'une erreur SOAP
      final fault = document.descendants
          .whereType<XmlElement>()
          .where((element) => element.name.local == 'Fault')
          .firstOrNull;

      if (fault != null) {
        final faultMessage = fault.descendants
            .whereType<XmlElement>()
            .where(
              (element) =>
          element.name.local == 'faultstring' ||
              element.name.local == 'Text',
        )
            .firstOrNull;

        throw Exception(
          faultMessage?.innerText ??
              'Erreur interne du serveur SOAP.',
        );
      }

      // Recherche du résultat
      final elements = document.descendants
          .whereType<XmlElement>()
          .toList();

      final result = elements
          .where(
            (element) =>
        element.name.local == '${operation}Result' ||
            element.name.local == 'return',
      )
          .firstOrNull;

      if (result != null) {
        return result.innerText.trim();
      }

      // Recherche de l'élément Response
      final responseElement = elements
          .where(
            (element) =>
        element.name.local == '${operation}Response',
      )
          .firstOrNull;

      if (responseElement != null) {
        final children = responseElement.childElements;

        if (children.isNotEmpty) {
          return children.first.innerText.trim();
        }
      }

      throw Exception(
        'Résultat de $operation introuvable. '
            'Vérifie la réponse XML et le WSDL.',
      );
    } catch (e) {
      print('ERREUR SOAP ($operation): $e');

      throw Exception(
        'Erreur lors de l’appel SOAP ($operation): $e',
      );
    }
  }

  // ==========================================
  // CALCUL DES JOURS RESTANTS
  // ==========================================

  Future<String> getJoursRestants(
      String dateEcheance,
      ) {
    return callSoap(
      'joursRestants',
      {
        'dateEcheance': dateEcheance,
      },
    );
  }

  // ==========================================
  // CALCUL DU NIVEAU D'URGENCE
  // ==========================================

  Future<String> getNiveauUrgence(
      String priorite,
      String dateEcheance,
      ) {
    return callSoap(
      'niveauUrgence',
      {
        'priorite': priorite,
        'dateEcheance': dateEcheance,
      },
    );
  }

  // ==========================================
  // PROTECTION DES CARACTERES XML
  // ==========================================

  String _escapeXml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}
