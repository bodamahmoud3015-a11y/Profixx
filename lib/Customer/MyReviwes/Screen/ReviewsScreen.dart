import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Customer/MyReviwes/Data/List_data.dart';
import 'package:profix/Customer/MyReviwes/Data/TradeTip.dart';
import 'package:profix/Customer/MyReviwes/Widget/Palette.dart';

import '../Widget/LiquidGlass.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen>
    with TickerProviderStateMixin {
  int _selectedTradeIndex = 0;
  int? _expandedTipIndex;

  late AnimationController _entranceController;
  late Animation<double> _headerFade;
  late AnimationController _cardController;
  late Animation<double> _cardAnim;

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

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _cardAnim = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutCubic,
    );
    _cardController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  void _selectTrade(int index) {
    if (index == _selectedTradeIndex) return;
    setState(() {
      _selectedTradeIndex = index;
      _expandedTipIndex = null;
    });
    _cardController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final trade = trades[_selectedTradeIndex];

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
              top: 340,
              left: -80,
              child: _glowOrb(200, trade.accentColor.withOpacity(0.10)),
            ),
            Positioned(
              bottom: 100,
              right: -60,
              child: _glowOrb(220, Palette.signal.withOpacity(0.07)),
            ),

            SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ── Header ──
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _headerFade,
                      child: _buildHeader(),
                    ),
                  ),

                  SliverToBoxAdapter(child: _buildTradeSelector()),

                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _cardAnim,
                      child: _buildHeroCard(trade),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                      child: _sectionLabel('Quick Tips', 'SWIPE TO EXPAND'),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return buildTipCard(
                            trade.tips[index],
                            index,
                            trade.accentColor,
                          );
                        },
                        childCount: trade.tips.length,
                      ),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Trade Tips',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Palette.textPrimary,
              letterSpacing: -0.8,
              height: 1.1,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Quick professional advice for every job',
            style: TextStyle(
              fontSize: 14,
              color: Palette.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTradeSelector() {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: trades.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final t = trades[index];
          final selected = _selectedTradeIndex == index;
          return GestureDetector(
            onTap: () => _selectTrade(index),
            child: AnimatedScale(
              scale: selected ? 1.0 : 0.95,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: LiquidGlass(
                borderRadius: 100,
                tinted: selected,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.emoji,
                        style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      t.trade,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : Palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroCard(TradeTip trade) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: LiquidGlass(
        borderRadius: 26,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: trade.accentColor.withOpacity(0.12),
                border: Border.all(
                  color: trade.accentColor.withOpacity(0.25),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  trade.emoji,
                  style: const TextStyle(fontSize: 30),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trade.trade,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Palette.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    trade.subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Palette.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: trade.accentColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: trade.accentColor.withOpacity(0.22),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${trade.tips.length} tips inside',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: trade.accentColor,
                        letterSpacing: 0.2,
                      ),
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

  Widget buildTipCard(Tip tip, int index, Color accent) {
    final expanded = _expandedTipIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() {
          _expandedTipIndex = expanded ? null : index;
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
                      color: accent.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accent.withOpacity(0.20),
                        width: 1,
                      ),
                    ),
                    child: Icon(tip.icon, size: 18, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tip.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Palette.textPrimary,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                  // Chevron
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
                      Container(
                          height: 0.5,
                          color: Palette.glassLine),
                      const SizedBox(height: 12),
                      Text(
                        tip.body,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: Palette.textMuted,
                          fontWeight: FontWeight.w400,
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
        Expanded(
            child: Container(height: 0.5, color: Palette.glassLine)),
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
          gradient: RadialGradient(
              colors: [color, color.withOpacity(0)]),
        ),
      ),
    );
  }
}

