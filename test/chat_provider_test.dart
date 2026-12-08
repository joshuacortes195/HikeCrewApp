import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/in_memory_hike_repository.dart';
import 'package:hike_crew/providers/chat_provider.dart';

import 'test_hikes.dart';

// week 4: the crew chat, sending, the order and deleting
void main() {
  late InMemoryHikeRepository repo;
  late ChatProvider chat;

  // signed in as josh with eagle rock's chat open
  setUp(() async {
    repo = InMemoryHikeRepository(hikes: threeHikes());
    chat = ChatProvider(repo)..setUser(josh);
    chat.open('eagle-rock');
    await settle();
  });

  test('starts empty, not loading', () {
    expect(chat.messages, isEmpty);
  });

  test('sent messages show up oldest first with your name', () async {
    await chat.send('first');
    await repo.sendMessage('eagle-rock', 'juan', 'Juan', 'second');
    await settle();
    expect(chat.messages!.map((m) => m.text), ['first', 'second']);
    expect(chat.messages!.first.authorName, 'Joshua Cortes');
    expect(chat.messages!.first.isMine('josh'), true);
  });

  test('blank messages are not sent', () async {
    expect(await chat.send('   '), false);
    await settle();
    expect(chat.messages, isEmpty);
  });

  test('delete takes the message away', () async {
    await chat.send('oops');
    await settle();
    await chat.delete(chat.messages!.single);
    await settle();
    expect(chat.messages, isEmpty);
  });

  test('a new person does not see the old chat until it opens again', () async {
    await chat.send('hi');
    await settle();
    chat.setUser(juan);
    expect(chat.messages, isNull);
  });
}
