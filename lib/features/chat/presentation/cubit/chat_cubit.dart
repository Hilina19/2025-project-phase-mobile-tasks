import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:start_up/features/auth/domain/entities/user.dart'; // <-- ADD IMPORT
import 'package:start_up/features/chat/domain/entities/chat.dart';
import 'package:start_up/features/chat/domain/entities/chat_user.dart'; // <-- ADD IMPORT
import 'package:start_up/features/chat/domain/entities/message.dart';
import 'package:start_up/features/chat/domain/repositories/chat_repository.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository chatRepository;
  StreamSubscription<Message>? _messageSubscription;

  ChatCubit({required this.chatRepository}) : super(ChatInitial()) {
    _listenToMessages();
  }

  void _listenToMessages() {
    _messageSubscription = chatRepository.getMessageStream().listen((
      newMessage,
    ) {
      if (state is MessagesLoaded) {
        final currentState = state as MessagesLoaded;
        final currentMessages = currentState.messages;
        if (currentMessages.any((msg) => msg.id == newMessage.id)) {
          return;
        }
        final updatedMessages = [newMessage, ...currentMessages];
        emit(MessagesLoaded(updatedMessages));
      }
    });
  }

  Future<void> getChatList() async {
    emit(ChatLoading());
    final failureOrChats = await chatRepository.getChatList();
    failureOrChats.fold(
      (failure) => emit(const ChatError('Failed to load chats.')),
      (chats) => emit(ChatListLoaded(chats)),
    );
  }

  Future<void> getMessages(String chatId) async {
    emit(ChatLoading());
    final failureOrMessages = await chatRepository.getMessages(chatId);
    failureOrMessages.fold(
      (failure) => emit(const ChatError('Failed to load messages.')),
      (messages) => emit(MessagesLoaded(messages)),
    );
  }

  Future<void> sendMessage(
    String chatId,
    String content,
    User currentUser,
  ) async {
    // --- OPTIMISTIC UI UPDATE ---
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      final currentMessages = currentState.messages;

      // THE FIX: Create a robust placeholder chat object.
      // We find the actual chat object from the user's chat list,
      // or create a dummy one if no messages exist yet.
      final Chat? chatContext = currentMessages.isNotEmpty
          ? currentMessages.first.chat
          : null;
      if (chatContext == null && currentMessages.isEmpty) {
        // This is a fallback for the very first message.
        // In a real app, you would pass the full Chat object to this method.
        print("Warning: Creating a dummy chat context for optimistic update.");
      }

      final optimisticMessage = Message(
        id: DateTime.now().toIso8601String(),
        sender: ChatUser(
          id: currentUser.id,
          name: currentUser.name,
          email: currentUser.email,
        ),
        content: content,
        type: 'text',
        // Use the found chat context, or a dummy one.
        chat:
            chatContext ??
            Chat(
              id: chatId,
              user1: ChatUser(id: '', name: '', email: ''),
              user2: ChatUser(id: '', name: '', email: ''),
            ),
      );

      final updatedMessages = [optimisticMessage, ...currentMessages];
      emit(MessagesLoaded(updatedMessages));
    }
    // ----------------------------

    // Send the actual message to the server in the background.
    await chatRepository.sendMessage(chatId, content);
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
