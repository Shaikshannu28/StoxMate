import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onInvestTap;
  final VoidCallback onSIPTap;
  final VoidCallback onBrokerTap;
  final VoidCallback onAnalysisTap;

  const QuickActions({
    super.key,
    required this.onInvestTap,
    required this.onSIPTap,
    required this.onBrokerTap,
    required this.onAnalysisTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildActionButton('Invest', Icons.trending_up, onInvestTap)),
        const SizedBox(width: 12),
        Expanded(child: _buildActionButton('SIP', Icons.autorenew, onSIPTap)),
        const SizedBox(width: 12),
        Expanded(child: _buildActionButton('Brokers', Icons.account_balance, onBrokerTap)),
        const SizedBox(width: 12),
        Expanded(child: _buildActionButton('Analysis', Icons.analytics, onAnalysisTap)),
      ],
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceVariant, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}