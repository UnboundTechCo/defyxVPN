import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';

/// Soon while the assistant answers or the question is about to be next.
const answerPoll = Duration(seconds: 3);

/// Further back in line: asking more often doesn't move it.
const linePoll = Duration(seconds: 15);

/// Nothing pending: only a support team reply on a ticket may come.
const idlePoll = Duration(seconds: 10);

/// How long the open chat waits before it asks for news.
Duration chatPollAfter(AssistantChat chat) {
  final line = chat.line;
  if (line != null && line.position > 2) return linePoll;
  return chat.waiting ? answerPoll : idlePoll;
}
