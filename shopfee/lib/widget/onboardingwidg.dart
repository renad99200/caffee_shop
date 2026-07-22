import 'package:flutter/material.dart';
import 'package:shopfee/screen_unit.dart';

class Onbordingwidg extends StatelessWidget {
  const Onbordingwidg({
    super.key,
    required this.txt,
    required this.txt2,
    required this.image,
    required this.height,
    required this.width,
  });

  final String txt;
  final String txt2;
  final String image;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         SizedBox(height: ScreenUnit.height /6,),
         SizedBox(
          height: ScreenUnit.height*0.3,
          width: ScreenUnit.width,
           child: Image.asset(
             image,
             height: height,
             width: width,
             fit: BoxFit.contain,
           ),
         ),
          
    
         SizedBox(height: ScreenUnit.height/9),
        Text(
          txt,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Color(0xFF3C3C3C),
          ),
        ),
    
        const SizedBox(height: 12),
    
        // النص
        Text(
          txt2,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Color(0xFF636366),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}