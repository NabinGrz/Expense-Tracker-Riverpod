import 'package:flutter/foundation.dart';

enum ChatRole { user, assistant, system }

class ToolInvocationInfo {
  final String toolName;
  final Map<String, dynamic> arguments;
  final dynamic result;
  final bool isError;

  const ToolInvocationInfo({
    required this.toolName,
    required this.arguments,
    this.result,
    this.isError = false,
  });

  ToolInvocationInfo copyWith({
    String? toolName,
    Map<String, dynamic>? arguments,
    dynamic result,
    bool? isError,
  }) {
    return ToolInvocationInfo(
      toolName: toolName ?? this.toolName,
      arguments: arguments ?? this.arguments,
      result: result ?? this.result,
      isError: isError ?? this.isError,
    );
  }
}

@immutable
class ChatMessage {
  final String id;
  final ChatRole role;
  final String content;
  final DateTime timestamp;
  final List<ToolInvocationInfo> toolInvocations;
  final bool isError;
  final String? statusMessage;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.toolInvocations = const [],
    this.isError = false,
    this.statusMessage,
  });

  bool get isUser => role == ChatRole.user;
  bool get isAssistant => role == ChatRole.assistant;
  bool get isSystem => role == ChatRole.system;

  ChatMessage copyWith({
    String? id,
    ChatRole? role,
    String? content,
    DateTime? timestamp,
    List<ToolInvocationInfo>? toolInvocations,
    bool? isError,
    String? statusMessage,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      toolInvocations: toolInvocations ?? this.toolInvocations,
      isError: isError ?? this.isError,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}
