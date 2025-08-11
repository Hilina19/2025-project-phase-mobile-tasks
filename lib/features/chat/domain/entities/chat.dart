import 'package:equatable/equatable.dart';
import 'chat_user.dart';
import 'message.dart';

class Chat extends Equatable {
  final String id;
  final ChatUser user1;
  final ChatUser user2;
  final Message? lastMessage;

  const Chat({
    required this.id,
    required this.user1,
    required this.user2,
    this.lastMessage,
  });

  @override
  List<Object?> get props => [id, user1, user2, lastMessage]; // <-- This line is corrected
}
