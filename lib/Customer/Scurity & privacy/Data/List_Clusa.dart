import 'package:flutter/material.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Widget/Palette.dart'
    show Palette;

import 'Clause.dart';

const List<Clause> clauses = [
  Clause(
    icon: Icons.handshake_outlined,
    title: '1. Acceptance of Terms',
    color: Palette.signal,
    paragraphs: [
      'By creating an account or using ProFix in any way, you agree to be bound by these Terms & Conditions and our Privacy Policy. If you do not agree, please do not use the app.',
      'You must be at least 18 years old, or the age of legal majority in Egypt, to create an account or request a service through ProFix.',
    ],
  ),
  Clause(
    icon: Icons.person_outline_rounded,
    title: '2. Your Account',
    color: Palette.purple,
    paragraphs: [
      'You are responsible for keeping your login details confidential and for all activity that happens under your account.',
      'The information you provide when registering (name, phone number, address, etc.) must be accurate and kept up to date. ProFix may suspend or remove accounts that contain false or misleading information.',
      'You may delete your account at any time from the app settings. Some information may be retained as required by law or to resolve disputes, as described in our Privacy Policy.',
    ],
  ),
  Clause(
    icon: Icons.build_circle_outlined,
    title: '3. Connecting With Craftsmen',
    color: Palette.warning,
    paragraphs: [
      'ProFix is a platform that connects customers with independent, third-party craftsmen (plumbers, carpenters, electricians, painters, AC technicians, mechanics). ProFix does not employ these craftsmen and is not itself a party to the service agreement formed between you and the craftsman.',
      'When you submit a booking or service request, you are entering into a direct agreement with the craftsman you selected. The price, timing, and scope of work shown in the app are estimates provided by the craftsman and may be adjusted once the job is assessed in person.',
      'ProFix makes reasonable efforts to verify the identity and stated experience of craftsmen listed on the platform, but does not guarantee the quality, safety, legality, or outcome of any work performed. You are encouraged to confirm credentials, agree on pricing, and inspect completed work before final payment.',
    ],
  ),
  Clause(
    icon: Icons.payments_outlined,
    title: '4. Bookings, Cancellations & Payments',
    color: Palette.success,
    paragraphs: [
      'When you book a service through ProFix, you agree to be available at the scheduled time and location, or to cancel within the timeframe shown in the app.',
      'Cancellation fees, if any, will be clearly displayed before you confirm a booking. Repeated late cancellations or no-shows may result in restrictions on your account.',
      'Payments may be made in cash directly to the craftsman or through any in-app payment method we offer. Where in-app payment is used, applicable fees and refund conditions will be shown before you confirm payment.',
      'Disputes about the price or quality of completed work should first be raised directly with the craftsman. ProFix may, at its discretion, help mediate disputes but is not obligated to issue refunds on the craftsman\'s behalf.',
    ],
  ),
  Clause(
    icon: Icons.menu_book_outlined,
    title: '5. Trade Tips & Content',
    color: Palette.teal,
    paragraphs: [
      'The tips, guides, and articles available in ProFix are provided for general informational purposes only and do not replace professional inspection, diagnosis, or advice for your specific situation.',
      'Always exercise caution with electrical, gas, structural, or other potentially hazardous work, and consult a licensed professional when in doubt. ProFix is not liable for damage or injury resulting from actions taken based on content in the app.',
    ],
  ),
  Clause(
    icon: Icons.gavel_outlined,
    title: '6. Limitation of Liability',
    color: Palette.danger,
    paragraphs: [
      'To the maximum extent permitted under Egyptian law, ProFix and its team are not liable for any indirect, incidental, or consequential damages arising from your use of the app, including damages caused by the acts or omissions of independent craftsmen.',
      'Nothing in these Terms limits any liability that cannot lawfully be excluded under applicable consumer protection law in Egypt.',
    ],
  ),
  Clause(
    icon: Icons.block_outlined,
    title: '7. Prohibited Conduct',
    color: Palette.danger,
    paragraphs: [
      'You agree not to misuse the app, including: submitting false bookings, harassing craftsmen or other users, attempting to bypass in-app payments to avoid agreed fees, or using the platform for any unlawful purpose.',
      'Craftsmen who use the platform agree not to misrepresent their qualifications, pricing, or availability to customers.',
      'ProFix reserves the right to suspend or terminate accounts that violate these Terms.',
    ],
  ),
  Clause(
    icon: Icons.copyright_outlined,
    title: '8. Intellectual Property',
    color: Palette.purple,
    paragraphs: [
      'The ProFix name, logo, app design, and original written content belong to ProFix. You may not copy, reproduce, or redistribute this material without prior written permission.',
    ],
  ),
  Clause(
    icon: Icons.update_outlined,
    title: '9. Changes to These Terms',
    color: Palette.warning,
    paragraphs: [
      'We may update these Terms from time to time to reflect changes in our services or legal requirements. We will notify you of material changes through the app. Continued use of ProFix after changes take effect means you accept the updated Terms.',
    ],
  ),
  Clause(
    icon: Icons.balance_outlined,
    title: '10. Governing Law',
    color: Palette.signal,
    paragraphs: [
      'These Terms are governed by the laws of the Arab Republic of Egypt. Any dispute arising from your use of ProFix will be subject to the exclusive jurisdiction of the competent courts in Egypt.',
    ],
  ),
];
