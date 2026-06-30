import 'package:flutter/material.dart';
import 'package:profix/Customer/MyReviwes/Data/TradeTip.dart';
import 'package:profix/Customer/MyReviwes/Widget/Palette.dart';

const List<TradeTip> trades = [
  TradeTip(
    emoji: '🚰',
    trade: 'Plumber',
    subtitle: 'Pipes, leaks & fixtures',
    accentColor: Palette.signal,
    tips: [
      Tip(
        icon: Icons.water_drop_outlined,
        title: 'Know your shutoff valve',
        body:
            'Before anything leaks badly, find your main water shutoff valve. Turning it off in the first 60 seconds can save thousands in water damage.',
      ),
      Tip(
        icon: Icons.thermostat_outlined,
        title: 'Protect pipes in winter',
        body:
            'Wrap exposed pipes with foam insulation before cold nights. A frozen pipe can burst and cause serious flooding.',
      ),
      Tip(
        icon: Icons.warning_amber_outlined,
        title: 'Never ignore slow drains',
        body:
            'A slow drain is a warning, not just an annoyance. Catching a blockage early costs far less than clearing a full clog later.',
      ),
      Tip(
        icon: Icons.build_outlined,
        title: 'Use thread tape on fittings',
        body:
            'Always wrap threaded pipe joints with PTFE tape before connecting them. A dry joint almost always drips eventually.',
      ),
    ],
  ),
  TradeTip(
    emoji: '🔨',
    trade: 'Carpenter',
    subtitle: 'Wood, furniture & structures',
    accentColor: Palette.warning,
    tips: [
      Tip(
        icon: Icons.straighten_outlined,
        title: 'Measure twice, cut once',
        body:
            'The oldest rule in carpentry holds true every single time. A second measurement costs seconds; a wrong cut costs material and time.',
      ),
      Tip(
        icon: Icons.grain_outlined,
        title: 'Sand with the grain',
        body:
            'Always sand along the wood grain, never across it. Cross-grain scratches show through every finish coat.',
      ),
      Tip(
        icon: Icons.compress_outlined,
        title: 'Clamp while glue dries',
        body:
            'Wood glue needs pressure to bond properly. Even if the joint feels solid, clamp it for the full time on the label.',
      ),
      Tip(
        icon: Icons.wb_sunny_outlined,
        title: 'Let wood acclimatise',
        body:
            'New timber should sit in the room where it will be installed for at least 48 hours. Wood expands and contracts with humidity.',
      ),
    ],
  ),
  TradeTip(
    emoji: '💡',
    trade: 'Electrician',
    subtitle: 'Wiring & installation',
    accentColor: Color(0xFFFFCC00),
    tips: [
      Tip(
        icon: Icons.power_off_outlined,
        title: 'Always cut the breaker first',
        body:
            'Before touching any wire, switch off the relevant circuit breaker and verify with a non-contact tester. Assume every wire is live until proven otherwise.',
      ),
      Tip(
        icon: Icons.cable_outlined,
        title: 'Never overload a socket',
        body:
            'Each socket circuit has a rating. Plug-in adapters stacked on adapters are a fire risk. Spread loads across separate circuits.',
      ),
      Tip(
        icon: Icons.bolt_outlined,
        title: 'Check earthing on old homes',
        body:
            'Homes built before 1970 often have ungrounded outlets. An ungrounded circuit cannot safely power modern appliances.',
      ),
      Tip(
        icon: Icons.light_outlined,
        title: 'Match bulb wattage to the fitting',
        body:
            'Fitting ratings exist for a reason. Exceeding the wattage overheats the socket and can melt the insulation over time.',
      ),
    ],
  ),
  TradeTip(
    emoji: '🎨',
    trade: 'Painter',
    subtitle: 'Paint & finishing',
    accentColor: Palette.purple,
    tips: [
      Tip(
        icon: Icons.format_paint_outlined,
        title: 'Prep is 80% of the job',
        body:
            'Filling cracks, sanding, and applying primer determines the final result more than the paint brand you choose.',
      ),
      Tip(
        icon: Icons.layers_outlined,
        title: 'Two thin coats beat one thick',
        body:
            'A thick coat drips, takes longer to dry, and often looks patchy. Two thin coats dry faster and give a smoother, more even finish.',
      ),
      Tip(
        icon: Icons.wb_cloudy_outlined,
        title: 'Avoid painting in direct sun',
        body:
            'Hot, sunny surfaces cause paint to dry too fast, leaving brush marks and poor adhesion. Early morning is the best time for exterior work.',
      ),
      Tip(
        icon: Icons.water_outlined,
        title: 'Clean brushes immediately',
        body:
            'Water-based paint in a brush dries within minutes. Rinse under running water right after use and the brush lasts for years.',
      ),
    ],
  ),
  TradeTip(
    emoji: '❄️',
    trade: 'AC Technician',
    subtitle: 'Cooling & ventilation',
    accentColor: Palette.teal,
    tips: [
      Tip(
        icon: Icons.air_outlined,
        title: 'Clean filters monthly',
        body:
            'A clogged filter makes the unit work twice as hard and uses 15–20% more electricity. Cleaning it takes two minutes.',
      ),
      Tip(
        icon: Icons.thermostat_outlined,
        title: 'Set it, don\'t chase it',
        body:
            'Setting the thermostat to 24°C and leaving it is more efficient than constantly adjusting between 18°C and 28°C.',
      ),
      Tip(
        icon: Icons.leak_add_outlined,
        title: 'Watch for water around the unit',
        body:
            'Pooling water under an indoor unit means a blocked drain line. Left untreated it causes mould and ceiling damage.',
      ),
      Tip(
        icon: Icons.schedule_outlined,
        title: 'Service once a year',
        body:
            'An annual professional service cleans the coils, checks refrigerant levels, and catches problems before the hottest month arrives.',
      ),
    ],
  ),
  TradeTip(
    emoji: '🔧',
    trade: 'Mechanic',
    subtitle: 'Repairs & maintenance',
    accentColor: Palette.danger,
    tips: [
      Tip(
        icon: Icons.oil_barrel_outlined,
        title: 'Check oil every month',
        body:
            'Low oil is the single most common cause of engine damage. A quick dipstick check takes 30 seconds and prevents catastrophic repairs.',
      ),
      Tip(
        icon: Icons.tire_repair_outlined,
        title: 'Tyre pressure saves fuel',
        body:
            'Under-inflated tyres increase rolling resistance. Keeping them at the recommended pressure cuts fuel consumption by up to 3%.',
      ),
      Tip(
        icon: Icons.battery_charging_full_outlined,
        title: 'Don\'t ignore warning lights',
        body:
            'A dashboard warning light that stays on is never "probably fine." Early diagnosis costs far less than the failure it predicts.',
      ),
      Tip(
        icon: Icons.water_drop_outlined,
        title: 'Top up coolant before summer',
        body:
            'Engine overheating in traffic is almost always preventable. Check the coolant reservoir level before the hot season starts.',
      ),
    ],
  ),
];
