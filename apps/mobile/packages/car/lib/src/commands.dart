import 'package:flutter/foundation.dart';

/// What a tap on the car's screen asks the phone app to do. A row carries it
/// as its action id ([CarCommand.id]); the platform sends the id back and
/// [CarCommand.parse] turns it into the command again.
@immutable
sealed class CarCommand {
  const CarCommand();

  /// The action id: a verb and its arguments, each percent-encoded, split by
  /// `|`.
  String get id => [_verb, ..._args.map(Uri.encodeComponent)].join('|');

  String get _verb;
  List<String> get _args => const <String>[];

  /// The command of an action id, or null for an id this version does not
  /// know.
  static CarCommand? parse(String id) {
    final parts = id.split('|');
    final verb = parts.first;
    final args = parts.skip(1).map(Uri.decodeComponent).toList(growable: false);
    String arg(int i) => i < args.length ? args[i] : '';
    bool flag(int i) => arg(i) == '1';
    final command = switch (verb) {
      'call' => CallNumber(arg(0), name: arg(1)),
      'vm.play' => PlayVoicemail(arg(0)),
      'vm.stop' => const StopVoicemail(),
      'vm.heard' => MarkVoicemail(arg(0), heard: flag(1)),
      'vm.delete' => DeleteVoicemail(arg(0)),
      'status' => SetStatus(arg(0)),
      'queue' => SetQueue(arg(0), loggedIn: flag(1)),
      'room' => JoinRoom(arg(0)),
      'meeting' => JoinMeeting(arg(0)),
      'system' => SwitchSystem(arg(0)),
      'call.answer' => const AnswerCall(),
      'call.decline' => const DeclineCall(),
      'call.hangup' => const HangUp(),
      'call.mute' => SetMuted(muted: flag(0)),
      'call.hold' => SetHeld(held: flag(0)),
      'call.swap' => const SwapCalls(),
      'call.transfer' => TransferCall(arg(0)),
      'call.add' => AddToCall(arg(0)),
      _ => null,
    };
    return command != null && command.isValid ? command : null;
  }

  /// Whether the arguments are there.
  bool get isValid => _args.every((a) => a.isNotEmpty);

  @override
  bool operator ==(Object other) => other is CarCommand && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CarCommand($id)';
}

/// Call a number on the phone system in use.
final class CallNumber extends CarCommand {
  const CallNumber(this.number, {this.name = ''});

  final String number;

  /// Who it is, for the call screen while the phone system finds out.
  final String name;

  @override
  String get _verb => 'call';
  @override
  List<String> get _args => [number, name];
  @override
  bool get isValid => number.trim().isNotEmpty;
}

/// Play a voicemail message over the car.
final class PlayVoicemail extends CarCommand {
  const PlayVoicemail(this.messageId);
  final String messageId;
  @override
  String get _verb => 'vm.play';
  @override
  List<String> get _args => [messageId];
}

final class StopVoicemail extends CarCommand {
  const StopVoicemail();
  @override
  String get _verb => 'vm.stop';
}

final class MarkVoicemail extends CarCommand {
  const MarkVoicemail(this.messageId, {required this.heard});
  final String messageId;
  final bool heard;
  @override
  String get _verb => 'vm.heard';
  @override
  List<String> get _args => [messageId, heard ? '1' : '0'];
}

final class DeleteVoicemail extends CarCommand {
  const DeleteVoicemail(this.messageId);
  final String messageId;
  @override
  String get _verb => 'vm.delete';
  @override
  List<String> get _args => [messageId];
}

final class SetStatus extends CarCommand {
  const SetStatus(this.statusId);
  final String statusId;
  @override
  String get _verb => 'status';
  @override
  List<String> get _args => [statusId];
}

final class SetQueue extends CarCommand {
  const SetQueue(this.queueId, {required this.loggedIn});
  final String queueId;
  final bool loggedIn;
  @override
  String get _verb => 'queue';
  @override
  List<String> get _args => [queueId, loggedIn ? '1' : '0'];
}

/// Join a conference room, audio only; the app sends a PIN it has.
final class JoinRoom extends CarCommand {
  const JoinRoom(this.roomId);
  final String roomId;
  @override
  String get _verb => 'room';
  @override
  List<String> get _args => [roomId];
}

/// Join a meeting by phone, audio only.
final class JoinMeeting extends CarCommand {
  const JoinMeeting(this.meetingId);
  final String meetingId;
  @override
  String get _verb => 'meeting';
  @override
  List<String> get _args => [meetingId];
}

/// Make another phone system the one in use.
final class SwitchSystem extends CarCommand {
  const SwitchSystem(this.systemId);
  final String systemId;
  @override
  String get _verb => 'system';
  @override
  List<String> get _args => [systemId];
}

final class AnswerCall extends CarCommand {
  const AnswerCall();
  @override
  String get _verb => 'call.answer';
}

final class DeclineCall extends CarCommand {
  const DeclineCall();
  @override
  String get _verb => 'call.decline';
}

final class HangUp extends CarCommand {
  const HangUp();
  @override
  String get _verb => 'call.hangup';
}

final class SetMuted extends CarCommand {
  const SetMuted({required this.muted});
  final bool muted;
  @override
  String get _verb => 'call.mute';
  @override
  List<String> get _args => [muted ? '1' : '0'];
}

final class SetHeld extends CarCommand {
  const SetHeld({required this.held});
  final bool held;
  @override
  String get _verb => 'call.hold';
  @override
  List<String> get _args => [held ? '1' : '0'];
}

final class SwapCalls extends CarCommand {
  const SwapCalls();
  @override
  String get _verb => 'call.swap';
}

/// Send the call on to a number at once.
final class TransferCall extends CarCommand {
  const TransferCall(this.number);
  final String number;
  @override
  String get _verb => 'call.transfer';
  @override
  List<String> get _args => [number];
}

/// Bring a third person into the call.
final class AddToCall extends CarCommand {
  const AddToCall(this.number);
  final String number;
  @override
  String get _verb => 'call.add';
  @override
  List<String> get _args => [number];
}
