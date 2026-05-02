import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';

class NotesMentionWidget extends StatelessWidget {
  const NotesMentionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -5,
      bottom: -8,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: pinkColor,
          shape: BoxShape.circle,
        ),
        constraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
        child: const Text(
          '@',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class NotesUnreadCount extends StatelessWidget {
  final int unreadCount;
  const NotesUnreadCount({super.key, required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -5,
      top: -5,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: pinkColor,
          shape: BoxShape.circle,
        ),
        constraints: const BoxConstraints(
          minWidth: 18,
          minHeight: 18,
        ),
        child: Text(
          unreadCount < 100 ? unreadCount.toString() : "99+",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
