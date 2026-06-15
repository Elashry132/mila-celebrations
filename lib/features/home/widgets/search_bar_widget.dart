import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFE9E8E7),
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          SvgPicture.asset(
            'assets/icons/search.svg',
            width: 18,
            height: 18,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Find a service or vendor',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF7B7B7B),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
