import 'package:flutter/material.dart';

class FloatingChapterNav extends StatelessWidget {
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onChapterSelect;
  final String currentChapterName;

  const FloatingChapterNav({
    super.key,
    this.onPrevious,
    this.onNext,
    required this.onChapterSelect,
    required this.currentChapterName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      height: 60,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: Icon(
              Icons.skip_previous_rounded,
              size: 30,
              color: onPrevious != null ? Colors.white : Colors.grey[700],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onChapterSelect,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Text(
                  currentChapterName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.skip_next_rounded,
              size: 30,
              color: onNext != null ? Colors.white : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}