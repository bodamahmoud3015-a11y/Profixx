import 'package:flutter/material.dart';
import 'package:profix/Customer/Auth/Login/Screen/LoginScreenCustomer.dart';
import 'package:profix/File_Public/Onbording/BottomCircleClipper.dart';
import 'package:profix/File_Public/Onbording/RoleCard.dart';
import 'package:profix/Techincal/Auth/Login/Screen/LoginScreenTechical.dart';

class ProFixOnboardingScreen extends StatelessWidget {
  const ProFixOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff0D1B4C),
                  Color(0xff224DB8),
                  Color(0xffF2F2F2),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Stack(
                  children: [
                    ClipPath(
                      clipper: BottomCircleClipper(),
                      child: SizedBox(
                        width: screenWidth,
                        height: screenHeight * .58,
                        child: Image.asset(
                          'assets/image/ph1.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 30,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          const Text(
                            "WELCOME TO",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 3,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "PROFIX",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),

                        RoleCard(
                          title: "I'm a Customer",
                          subtitle: "Find & book home service professionals",
                          icon: Icons.person_outline,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreenCustomer(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        RoleCard(
                          title: "I'm a Technical",
                          subtitle: "Accept jobs & grow your business",
                          icon: Icons.work_outline,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreenTechincal(),
                              ),
                            );
                          },
                        ),

                        const Spacer(),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      'By continue, you agree to our Terms of\n',
                                ),
                                TextSpan(
                                  text: 'Service & Privacy',
                                  style: TextStyle(
                                    color: Color(0xffA9C6FF),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
