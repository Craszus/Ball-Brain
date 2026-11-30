import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import 'theme.dart';

/// Småmelding nederst: grønn med gullkant (se temaet), sentrert tekst. Med [onOpen] får den
/// en «Se»-knapp under teksten.
SnackBar appSnack(String text, {VoidCallback? onOpen}) {
  if (onOpen == null) return SnackBar(content: Text(text, textAlign: TextAlign.center));
  return SnackBar(
    duration: const Duration(seconds: 7),
    content: Builder(
      builder: (context) => Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: double.infinity, child: Text(text, textAlign: TextAlign.center)),
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            onOpen();
          },
          child: const Text('Se'),
        ),
      ]),
    ),
  );
}

/// Utfordringer skiller seg ut: gullkort med mørk, sentrert tekst og en knapp.
SnackBar challengeSnack(String text, {required VoidCallback onOpen}) => SnackBar(
      duration: const Duration(seconds: 7),
      backgroundColor: AppColors.gold,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.goldLighter, width: 2),
      ),
      content: Builder(
        builder: (context) => Column(mainAxisSize: MainAxisSize.min, children: [
          // hanskene i en rund brikke, som rister når varselet kommer
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 1100),
            builder: (context, t, child) => Transform.rotate(
                angle: math.sin(t * math.pi * 8) * 0.18 * (1 - t), child: child),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.pitch,
                border: Border.all(color: AppColors.ink, width: 2),
                image: const DecorationImage(
                    image: AssetImage('assets/art/challenge.webp'), fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.gold,
                minimumSize: const Size(160, 42)),
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              onOpen();
            },
            child: const Text('Se'),
          ),
        ]),
      ),
    );
