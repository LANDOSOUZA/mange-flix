// Testa se o app abre direto na tela de login, com os campos de
// usuário e senha visíveis.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('App abre na tela de login', (tester) async {
    await tester.pumpWidget(const MangeFlixApp());

    expect(find.text('Mange Flix'), findsOneWidget);
    expect(find.text('Usuário'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });
}
