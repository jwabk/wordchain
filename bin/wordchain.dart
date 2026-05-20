import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

String apiKey = '15BF65849B54A5317E91FDFEC83BE7B3';

List<String> used = [];

void main() async {
  print('CLI 끝말잇기 게임');
  print('"그만"을 입력하면 게임종료');

  stdout.write('시작 단어 입력: ');
  String? input = stdin.readLineSync();

  if (input == null) return;

  String userWord = input;
  String startChar = userWord[userWord.length - 1];
  String preWord = userWord;

  while (true) {
    if (userWord == '그만') {
      break;
    }

    if (userWord.length < 2) {
      print('두 글자 이상 입력하세요.');
    } else if (used.contains(userWord)) {
      print('이미 사용한 단어입니다.');
    } else {
      bool exists = await checkWord(userWord);

      if (!exists) {
        print('사전에 없는 단어입니다.');
      } else {
        used.add(userWord);

        String lastChar = userWord[userWord.length - 1];
        String preChar = preWord[preWord.length -1];

        if (startChar != preChar){
          print('$preChar로 시작하는 단어를 입력해주세요.');
        } else{
          String? computerWord = await findWord(lastChar);

          if (computerWord == null) {
            print('컴퓨터가 단어를 찾지 못했습니다.');
            print('당신의 승리!');
            break;
          }

        used.add(computerWord);
        print('컴퓨터: $computerWord');

        preWord = computerWord[computerWord.length - 1];
        }
      }
    }

    stdout.write('나: ');
    String? nextInput = stdin.readLineSync();
    if (nextInput == null) return;

    userWord = nextInput.trim();
    startChar = userWord[0];
  }
}

Future<bool> checkWord(String word) async {
  List<String> words = await searchWords(word);

  for (String w in words) {
    if (w == word) {
      return true;
    }
  }

  return false;
}





Future<String?> findWord(String startChar) async {
  List<String> words = await searchWords(startChar);

  List<String> possibleWords = [];

  for (String word in words) {
    if (word.startsWith(startChar) &&
        word.length >= 2 &&
        !used.contains(word) &&
        RegExp(r'^[가-힣]+$').hasMatch(word)) {
      possibleWords.add(word);
    }
  }

  if (possibleWords.isEmpty) {
    return null;
  }

  Random random = Random();
  return possibleWords[random.nextInt(possibleWords.length)];
}

Future<List<String>> searchWords(String query) async {
  String url =
      'https://opendict.korean.go.kr/api/search'
      '?certkey_no=1'
      '&key=$apiKey'
      '&target_type=search'
      '&req_type=xml'
      '&part=word'
      '&q=$query'
      '&sort=dict'
      '&start=1'
      '&num=50';

  var response = await http.get(Uri.parse(url));

  XmlDocument document = XmlDocument.parse(response.body);

  List<String> words = [];

  var items = document.findAllElements('item');

  for (var item in items) {
    var wordElements = item.findElements('word');

    if (wordElements.isNotEmpty) {
      String word = wordElements.first.innerText.trim();

      word = word.replaceAll('-', '');
      word = word.replaceAll('^', '');
      word = word.replaceAll(' ', '');

      words.add(word);
    }
  }

  return words.toSet().toList();
}