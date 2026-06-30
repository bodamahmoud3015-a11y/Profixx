import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Data/Clause.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Data/List_Clusa.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Widget/LiquidGlass.dart'
    show LiquidGlass;
import 'package:profix/Customer/Scurity%20&%20privacy/Widget/Palette.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen>
    with SingleTickerProviderStateMixin {
  int? _expandedIndex;

  late AnimationController _entranceController;
  late Animation<double> _headerFade;

  static const String _lastUpdated = 'June 29, 2026';

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.bgTop,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Palette.bgTop, Palette.bgBottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: _glowOrb(240, Palette.signal.withOpacity(0.09)),
            ),
            Positioned(
              top: 380,
              left: -80,
              child: _glowOrb(200, Palette.purple.withOpacity(0.08)),
            ),
            Positioned(
              bottom: 100,
              right: -60,
              child: _glowOrb(220, Palette.warning.withOpacity(0.07)),
            ),

            SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(context)),

                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _headerFade,
                      child: _buildHeaderCard(),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                      child: _sectionLabel('The Terms', 'TAP TO EXPAND'),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _buildClauseCard(clauses[index], index),
                        childCount: clauses.length,
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(child: _buildDisclaimerCard()),

                  SliverToBoxAdapter(child: _buildFooter()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: LiquidGlass(
              borderRadius: 14,
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Terms & Conditions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Palette.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: LiquidGlass(
        borderRadius: 26,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Palette.signal.withOpacity(0.12),
                border: Border.all(
                  color: Palette.signal.withOpacity(0.25),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: Palette.signal,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Please read carefully',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Palette.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last updated: $_lastUpdated',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Palette.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClauseCard(Clause clause, int index) {
    final expanded = _expandedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() {
          _expandedIndex = expanded ? null : index;
        }),
        child: LiquidGlass(
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: clause.color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: clause.color.withOpacity(0.20),
                        width: 1,
                      ),
                    ),
                    child: Icon(clause.icon, size: 18, color: clause.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      clause.title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Palette.textPrimary,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Palette.textFaint,
                      size: 22,
                    ),
                  ),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 0.5, color: Palette.glassLine),
                      const SizedBox(height: 12),
                      ...clause.paragraphs.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            p,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: Palette.textMuted,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 280),
                sizeCurve: Curves.easeOutCubic,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: LiquidGlass(
        borderRadius: 20,
        padding: const EdgeInsets.all(16),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: Palette.warning, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'This text is a general template and has not been reviewed by a lawyer. Before publishing ProFix, have these Terms reviewed by a licensed attorney in Egypt to ensure full compliance with Egyptian consumer protection, e-commerce, and data protection law.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Palette.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 60),
      child: Column(
        children: [
          Text(
            'Questions about these Terms? Contact support@profixapp.com',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Palette.textFaint,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '© ${DateTime.now().year} ProFix. All rights reserved.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Palette.textFaint,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, String eyebrow) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Palette.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.5, color: Palette.glassLine)),
        const SizedBox(width: 8),
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Palette.textFaint,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _glowOrb(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
        ),
      ),
    );
  }
}
