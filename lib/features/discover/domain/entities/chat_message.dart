class ChatMessage {
  const ChatMessage({
    required this.isUser,
    required this.text,
    this.actionTarget,
    this.actionLabel,
    this.professionalId,
    this.suggestedSlot,
    this.availableSlots,
    this.specialtyFilter,
    this.isLoading = false,
  });

  final bool isUser;
  final String text;
  final String? actionTarget;
  final String? actionLabel;
  final int? professionalId;
  final String? suggestedSlot;
  final List<String>? availableSlots;
  final String? specialtyFilter;
  final bool isLoading;
}
