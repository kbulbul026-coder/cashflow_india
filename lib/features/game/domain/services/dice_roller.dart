import 'dart:math';

abstract interface class DiceRoller {
  int rollDie();
}

class RandomDiceRoller implements DiceRoller {
  RandomDiceRoller([Random? random]) : _random = random ?? Random();

  final Random _random;

  @override
  int rollDie() => _random.nextInt(6) + 1;
}
