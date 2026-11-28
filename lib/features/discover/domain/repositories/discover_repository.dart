import '../entities/chat_message.dart';
import '../entities/professional.dart';

abstract class DiscoverRepository {
  List<Professional> getProfessionals();
  void toggleSaveProfessional(int id);
  List<String> getSlots();
  List<ChatMessage> getMessages();
  void addMessage(ChatMessage message);
  void clearMessages();
}
