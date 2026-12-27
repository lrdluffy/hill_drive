import 'package:flutter/material.dart';
import 'physics.dart';

/// Still picture of a car (body and two wheels) for the menus.
class CarImage extends StatelessWidget {
  final int car, paint;
  final double width;
  const CarImage(this.car, this.paint, this.width, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = cars[car];
    final m = width / (2 * (c.halfBase + c.radius + 0.25)); // pixels per metre
    return SizedBox(
      width: width,
      height: 2 * m,
      child: Stack(textDirection: TextDirection.ltr, children: [
        Image.asset(carAsset(car, paint), width: width, height: 2 * m, fit: BoxFit.fill),
        for (final side in [-1, 1])
          Positioned(
            left: width / 2 + (side * c.halfBase - c.radius) * m,
            top: (1.65 - c.radius) * m,
            child: Image.asset('assets/wheel.png', width: 2 * c.radius * m),
          ),
      ]),
    );
  }
}

const navy = Color(0xff14285a), cream = Color(0xfffdf6ee);
const orange = Color(0xffff7a1a), sky = Color(0xff1e88f5), gold = Color(0xffffcf3f);

String carAsset(int car, int paint) => 'assets/car${car}_$paint.png';

/// Sky to meadow background shared by the menu screens.
const background = BoxDecoration(
    gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0, 0.3, 0.85, 1],
        colors: [sky, Color(0xffcfe8ff), cream, Color(0xff8fd06a)]));

BoxDecoration card({bool selected = false}) => BoxDecoration(
    color: cream,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(width: 3, color: selected ? orange : Colors.white),
    boxShadow: const [
      BoxShadow(blurRadius: 8, offset: Offset(0, 4), color: Colors.black26)
    ]);
