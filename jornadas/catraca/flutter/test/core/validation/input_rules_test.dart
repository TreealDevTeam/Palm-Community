import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/core/validation/input_rules.dart';

void main() {
  group('nome', () {
    test('mantém só letras, acentos e espaços', () {
      expect(InputRules.filterName('João-Silva, Jr.! 123 @#'), 'JoãoSilva Jr ');
      expect(InputRules.filterName('Ação Çedilha Ünico'), 'Ação Çedilha Ünico');
    });

    test('remove símbolos de multiplicação e divisão', () {
      expect(InputRules.filterName('a×b÷c'), 'abc');
    });

    test('colapsa espaços e ignora espaço inicial', () {
      expect(InputRules.filterName('  Ana    Maria'), 'Ana Maria');
      expect(InputRules.sanitizeName('  Ana    Maria  '), 'Ana Maria');
    });

    test('limita o tamanho', () {
      final long = 'a' * 200;

      expect(InputRules.filterName(long).length, InputRules.nameMaxLength);
    });

    test('valida tamanho mínimo', () {
      expect(InputRules.isValidName('A'), isFalse);
      expect(InputRules.isValidName('   '), isFalse);
      expect(InputRules.isValidName('Ana'), isTrue);
    });
  });

  group('email', () {
    test('filtra caracteres, minúsculas e um único @', () {
      expect(
        InputRules.filterEmail(' Ana Silva@Gmail.COM '),
        'anasilva@gmail.com',
      );
      expect(InputRules.filterEmail('a@b@c.com'), 'a@bc.com');
      expect(InputRules.filterEmail('ana@@x.com'), 'ana@x.com');
      expect(InputRules.filterEmail('a<script>@x.com'), 'ascript@x.com');
    });

    test('aceita endereços válidos', () {
      expect(InputRules.isValidEmail('ana.silva+tag@empresa.com.br'), isTrue);
      expect(InputRules.isValidEmail('A@B.io'), isTrue);
    });

    test('rejeita endereços inválidos', () {
      for (final email in [
        '',
        'ana',
        'ana@',
        '@x.com',
        'ana@x',
        'ana@x.c',
        '.ana@x.com',
        'ana.@x.com',
        'a..b@x.com',
        'ana@-x.com',
        'ana@x-.com',
        'ana@x..com',
      ]) {
        expect(InputRules.isValidEmail(email), isFalse, reason: email);
      }
    });

    test('limita o tamanho do e-mail', () {
      expect(
        InputRules.filterEmail('a' * 300).length,
        InputRules.emailMaxLength,
      );
    });
  });

  group('telefone', () {
    test('formata com código do país, DDD e número', () {
      expect(InputRules.formatPhone('43996532604'), '+55 43 996532604');
      expect(InputRules.formatPhone('4'), '+55 4');
      expect(InputRules.formatPhone('43'), '+55 43');
      expect(InputRules.formatPhone('439'), '+55 43 9');
    });

    test('mantém só números e é idempotente', () {
      expect(InputRules.formatPhone('(43) 99653-2604 abc'), '+55 43 996532604');
      expect(InputRules.formatPhone('+55 43 996532604'), '+55 43 996532604');
    });

    test('aceita colagem com 55 na frente', () {
      expect(InputRules.formatPhone('5543996532604'), '+55 43 996532604');
    });

    test('trata 55 inicial curto como DDD', () {
      expect(InputRules.formatPhone('55'), '+55 55');
      expect(InputRules.formatPhone('+55 55 9'), '+55 55 9');
    });

    test('limita a 11 dígitos nacionais', () {
      expect(InputRules.formatPhone('439965326041234'), '+55 43 996532604');
    });

    test('apagar até o prefixo limpa o campo', () {
      expect(InputRules.formatPhone('+55 '), '');
      expect(InputRules.formatPhone('+55'), '');
      expect(InputRules.formatPhone(''), '');
    });

    test('valida celular e fixo', () {
      expect(InputRules.isValidPhone('43996532604'), isTrue);
      expect(InputRules.isValidPhone('4332654321'), isTrue);
    });

    test('rejeita números inválidos', () {
      for (final phone in [
        '',
        '43',
        '439965326',
        '4399653260',
        '00996532604',
        '43896532604',
      ]) {
        expect(InputRules.isValidPhone(phone), isFalse, reason: phone);
      }
    });
  });
}
