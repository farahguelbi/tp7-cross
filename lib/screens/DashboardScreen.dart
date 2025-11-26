import 'package:flutter/material.dart';
import 'package:tp7_front/models/note.dart';
import 'dart:math' as math; // Pour le CustomPainter

class DashboardScreen extends StatelessWidget {
  final Map etudiant;
  final List<Note> notesEtudiant;
  final List matieres;
  final Map<int, Map<String, dynamic>> statistiquesParMatiere;
  final double moyenneGenerale;
  final Color primaryColor;

  const DashboardScreen({
    super.key,
    required this.etudiant,
    required this.notesEtudiant,
    required this.matieres,
    required this.statistiquesParMatiere,
    required this.moyenneGenerale,
    required this.primaryColor,
  });

  // --- Fonctions de Logique (Non Changées) ---

  Color _getColorForNote(double note) {
    if (note >= 16) return Colors.green;
    if (note >= 14) return Colors.lightGreen;
    if (note >= 12) return Colors.orange;
    if (note >= 10) return Colors.deepOrange;
    return Colors.red;
  }

  String _getMention(double moyenne) {
    if (moyenne >= 16) return "Très Bien";
    if (moyenne >= 14) return "Bien";
    if (moyenne >= 12) return "Assez Bien";
    if (moyenne >= 10) return "Passable";
    return "Insuffisant";
  }

  IconData _getIconForMention(double moyenne) {
    if (moyenne >= 16) return Icons.emoji_events;
    if (moyenne >= 14) return Icons.star;
    if (moyenne >= 12) return Icons.thumb_up;
    if (moyenne >= 10) return Icons.check_circle;
    return Icons.trending_down;
  }

  // --- Méthode Build et Nouveaux Widgets de Design ---

  @override
  Widget build(BuildContext context) {
    final mention = _getMention(moyenneGenerale);
    final mentionIcon = _getIconForMention(moyenneGenerale);
    final stats = statistiquesParMatiere;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Dashboard - ${etudiant['nom']}'),
        backgroundColor: Colors.white, // AppBar plus claire
        elevation: 1, // Légère ombre
        foregroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête étudiant
            _buildStudentHeaderNew(),
            const SizedBox(height: 25),

            // Carte Moyenne Générale (Circulaire)
            _buildMoyenneGeneraleCircularCard(mention, mentionIcon),
            const SizedBox(height: 25),

            // Statistiques rapides
            _buildQuickStatsNew(),
            const SizedBox(height: 30),

            // Titre section matières
            Text(
              '📚 Détails par Matière',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 15),

            // Liste des matières
            if (stats.isNotEmpty)
              ...stats.entries.map((entry) => _buildMatiereCardNew(entry))
            else
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentHeaderNew() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Text(
              '${etudiant['prenom']?[0] ?? ''}${etudiant['nom']?[0] ?? ''}',
              style: TextStyle(
                color: primaryColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${etudiant['prenom']} ${etudiant['nom']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Classe: ${etudiant['classe']?['nomClass'] ?? 'N/A'} (NCE: ${etudiant['id']})',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoyenneGeneraleCircularCard(String mention, IconData mentionIcon) {
    final color = _getColorForNote(moyenneGenerale);
    final progress = notesEtudiant.isEmpty ? 0.0 : moyenneGenerale / 20;

    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Indicateur de progression circulaire
            SizedBox(
              width: 200,
              height: 200,
              child: CustomPaint(
                painter: ProgressRingPainter(
                  progress: progress,
                  backgroundColor: Colors.grey[200]!,
                  progressColor: color,
                  strokeWidth: 12.0,
                ),
              ),
            ),
            // Contenu du cercle
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  notesEtudiant.isEmpty ? '-' : moyenneGenerale.toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
                Text(
                  'Moyenne',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    mention,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStatsNew() {
    if (notesEtudiant.isEmpty) return const SizedBox.shrink();

    final notes = notesEtudiant.map((n) => n.valeurNote).toList();
    final noteMin = notes.reduce((a, b) => a < b ? a : b);
    final noteMax = notes.reduce((a, b) => a > b ? a : b);
    final nombreMatieres = statistiquesParMatiere.length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCardNew(
            icon: Icons.trending_down,
            label: 'Note Min',
            value: noteMin.toStringAsFixed(2),
            color: Colors.red,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCardNew(
            icon: Icons.trending_up,
            label: 'Note Max',
            value: noteMax.toStringAsFixed(2),
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCardNew(
            icon: Icons.school,
            label: 'Matières',
            value: '$nombreMatieres',
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCardNew({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatiereCardNew(MapEntry<int, Map<String, dynamic>> entry) {
    final stat = entry.value;
    final moyenne = stat['moyenne'] as double;
    final color = _getColorForNote(moyenne);
    final progress = moyenne / 20;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.1), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.book_outlined, color: primaryColor, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    stat['nomMatiere'],
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: primaryColor.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
              Text(
                '${moyenne.toStringAsFixed(2)} / 20',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Indicateur de progression
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              color: color,
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 15),
          // Statistiques détaillées
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItemNew('Notes', '${stat['nombre']}', primaryColor),
              _buildStatItemNew('Min', stat['min'].toStringAsFixed(2), Colors.red),
              _buildStatItemNew('Max', stat['max'].toStringAsFixed(2), Colors.green),
              _buildStatItemNew('Total', stat['total'].toStringAsFixed(1), Colors.blueGrey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItemNew(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.assessment_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune note enregistrée',
            style: TextStyle(
              fontSize: 18,
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Commencez à ajouter des notes pour voir les statistiques.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// CustomPainter pour l'indicateur de progression circulaire
class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  ProgressRingPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);

    // Peindre le fond de l'anneau
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Peindre la progression
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    // L'arc commence à 12h (pi/2) et va dans le sens des aiguilles d'une montre
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}