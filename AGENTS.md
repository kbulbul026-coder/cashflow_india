# AGENTS.md — Cashflow India (Flutter)

## Architecture & State Management
- Use Clean Architecture: keep UI widgets separate from financial and turn logic.
- Use Bloc (flutter_bloc) for all game state, multiplayer turns, and Financial Statement calculations.
- Support Hindi and English dynamically using flutter_localizations and a LocaleCubit toggle.
- Run `flutter analyze` and `flutter test` after every major change.

## Game & Indian Context Rules
- Currency: Indian Rupee (₹ INR).
- Implement Two-Track Board (Rat Race inner loop, Fast Track outer loop) using CustomPainter and Path.computeMetrics().
- Every player must have an Income Statement (Salary + Passive Income - Total Expenses = Monthly Cash Flow) and Balance Sheet (Assets vs Liabilities).
- Escape condition: Total Passive Income > Total Expenses -> move to Fast Track (100x Rat Race Passive Income).