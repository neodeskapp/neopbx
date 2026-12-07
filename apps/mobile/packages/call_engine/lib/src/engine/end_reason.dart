import '../models/call_state.dart';
import '../sip/sip_ua.dart';

const Set<String> _networkCauses = <String>{
  'connection_error',
  'request_timeout',
  'rtp_timeout',
  'dialog_error',
  'no_ack',
};

const Set<String> _remoteHangupCauses = <String>{
  'terminated',
  'canceled',
  'bye',
};

/// Maps a low-level [SipSessionEnd] to the call engine's fixed [CallEndReason].
///
/// Matches `endReason` in `web-ui/src/lib/softphone/softphone.ts`.
CallEndReason mapSessionEndReason(
  SipSessionEnd end, {
  required bool transferredOk,
}) {
  if (transferredOk) {
    return CallEndReason.transferred;
  }
  if (end.answeredElsewhere || end.cause == 'answered_elsewhere') {
    return CallEndReason.answeredElsewhere;
  }
  if (end.cause == 'user_denied_media_access' || end.cause == 'microphone') {
    return CallEndReason.microphoneError;
  }
  if (end.originator == SipEndOriginator.local) {
    if (end.cause == 'declined') {
      return CallEndReason.declined;
    }
    return CallEndReason.localHangup;
  }

  final s = end.statusCode;
  final c = end.cause;
  if (s == 486 || s == 600 || c == 'busy') {
    return CallEndReason.busy;
  }
  if (s == 603 || c == 'rejected' || c == 'declined') {
    return CallEndReason.declined;
  }
  if (s == 404 ||
      s == 484 ||
      s == 604 ||
      c == 'not_found' ||
      c == 'address_incomplete') {
    return CallEndReason.notFound;
  }
  if (s == 408 || s == 487 || c == 'no_answer') {
    return CallEndReason.noAnswer;
  }
  if (s == 480 || s == 410 || s == 503 || c == 'unavailable') {
    return CallEndReason.unavailable;
  }
  if (_networkCauses.contains(c)) {
    return CallEndReason.lostNetwork;
  }
  if (end.originator == SipEndOriginator.remote &&
      _remoteHangupCauses.contains(c)) {
    return CallEndReason.remoteHangup;
  }
  return CallEndReason.failed;
}
