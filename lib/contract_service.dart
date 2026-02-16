import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:legaacy_beats_318/models/cart_item.dart';
import 'package:legaacy_beats_318/models/lease_option.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ContractService {
  Future<Uint8List> generateContractPdf(CartItem item, {String buyerName = 'L\'Acheteur'}) async {
    final pdf = pw.Document();

    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    final String currentDate = formatter.format(DateTime.now());

    final String rightsAndLimits = _getRightsAndLimits(item.leaseOption);
    final String deliveryFiles = _getDeliveryFiles(item.leaseOption);
    final String creditClause = "(Prod. ${item.beat.artist})";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader(),
          pw.Header(level: 1, text: 'CONTRAT DE LICENCE D\'ENREGISTREMENT SONORE'),
          pw.Paragraph(text: 'Ce contrat est conclu le $currentDate (la "Date d\'Effet"),\n\n'),
          pw.Paragraph(text: 'ENTRE :\n${item.beat.artist} (ci-après le "CONCÉDANT"),\n\nET\n\n$buyerName (ci-après le "PRENEUR DE LICENCE").\n\n'),
          pw.Header(level: 2, text: 'PRÉAMBULE'),
          pw.Paragraph(text: 'Le Concédant est le seul propriétaire et détenteur des droits d\'auteur sur l\'enregistrement sonore intitulé "${item.beat.title}" (ci-après le "Beat"). Le Preneur de Licence souhaite obtenir une licence pour utiliser le Beat afin de créer un nouvel enregistrement sonore (la "Nouvelle Œuvre").\n\nEn considération du paiement de ${item.leaseOption.price.toStringAsFixed(2)}€ par le Preneur de Licence, les parties conviennent de ce qui suit :\n\n'),
          _buildSectionTitle('1. LIVRAISON'),
          pw.Paragraph(text: 'Le Concédant s\'engage à livrer au Preneur de Licence les fichiers suivants : $deliveryFiles. La livraison sera effectuée par voie électronique dans les 48 heures suivant la réception du paiement.\n\n'),
          _buildSectionTitle('2. DROITS ACCORDÉS'),
          pw.Paragraph(text: 'Le Concédant accorde au Preneur de Licence une licence ${item.leaseOption.isExclusive ? 'EXCLUSIVE' : 'NON-EXCLUSIVE'} d\'utiliser le Beat pour la création d\'UNE (1) seule Nouvelle Œuvre. Cette licence est mondiale et sa durée est perpétuelle, sous réserve des limitations suivantes :\n\n'),
          pw.Padding(padding: const pw.EdgeInsets.only(left: 20), child: pw.Paragraph(text: rightsAndLimits)),
          _buildSectionTitle('3. RESTRICTIONS D\'USAGE'),
          pw.Paragraph(text: 'Le Preneur de Licence NE PEUT PAS, en aucune circonstance :\n\ta) Revendre, louer, prêter ou transférer le Beat ou les droits de cette licence à un tiers.\n\tb) Enregistrer le Beat ou la Nouvelle Œuvre auprès d\'un système de reconnaissance de contenu (tel que YouTube Content ID) sans l\'autorisation écrite expresse du Concédant.\n\tc) Utiliser le Beat dans un contexte pornographique, diffamatoire ou illégal.\n${item.leaseOption.isExclusive ? '' : '\td) Le Concédant conserve le droit de concéder d\'autres licences pour l\'utilisation du Beat.'}\n\n'),
          _buildSectionTitle('4. CRÉDIT DE PRODUCTION'),
          pw.Paragraph(text: 'Le Preneur de Licence s\'engage à créditer le Concédant de manière claire et visible sur tous les supports de distribution de la Nouvelle Œuvre, sous la forme suivante : $creditClause. L\'omission de ce crédit constitue une violation substantielle de ce contrat.\n\n'),
          _buildSectionTitle('5. GARANTIES'),
          pw.Paragraph(text: 'Le Concédant garantit qu\'il est le créateur original du Beat et qu\'il détient tous les droits nécessaires pour accorder cette licence. Le Concédant garantit que le Beat ne viole les droits d\'auteur d\'aucun tiers.\n\n'),
          _buildSectionTitle('6. DROIT APPLICABLE'),
          pw.Paragraph(text: 'Ce contrat est régi par le droit français. Tout litige relatif à son interprétation ou à son exécution sera de la compétence exclusive des tribunaux de Paris.\n\n'),
          pw.Paragraph(text: 'Les parties déclarent avoir lu et compris l\'intégralité de ce contrat.\n\n'),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Paragraph(text: 'LE CONCÉDANT :\n${item.beat.artist}'),
            pw.Paragraph(text: 'LE PRENEUR DE LICENCE :\n$buyerName'),
          ]),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader() {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Text('318 LEGAACY BEATS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24, color: PdfColors.black)),
    );
  }

  pw.Widget _buildSectionTitle(String title) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10, bottom: 5),
      child: pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
    );
  }

  String _getDeliveryFiles(LeaseOption option) {
    if (option.isExclusive) {
      return 'MP3, WAV, et pistes séparées (stems).';
    }
    if (option.title.toUpperCase().contains('WAV')) {
      return 'MP3 et WAV.';
    }
    return 'MP3.';
  }

  String _getRightsAndLimits(LeaseOption option) {
    if (option.isExclusive) {
      return '''
- Distribution de copies : Illimitée.
- Streams audio/vidéo : Illimités.
- Vidéos musicales : Illimitées.
- Performances lucratives : Illimitées.
- Diffusion radio : Illimitée.
- Monétisation YouTube : Autorisée.
- Le Beat sera retiré de la vente après cet achat.''';
    }
    if (option.title.toUpperCase().contains('WAV')) {
      return '''
- Distribution de copies : Limitée à 5,000 unités.
- Streams audio/vidéo : Limités à 500,000 au total.
- Vidéos musicales : 1 vidéo autorisée, monétisable.
- Performances lucratives : Autorisées.
- Diffusion radio : Limitée à 2 stations de radio.''';
    }
    // Default to MP3 Lease
    return '''
- Distribution de copies : Limitée à 2,500 unités.
- Streams audio/vidéo : Limités à 50,000 au total.
- Vidéos musicales : 1 vidéo autorisée, non monétisable.
- Performances lucratives : Non autorisées.
- Diffusion radio : Non autorisée.''';
  }
}
