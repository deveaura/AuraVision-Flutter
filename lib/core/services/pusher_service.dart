import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../shared/repositories/shared_repository.dart';

class PusherService {
  PusherService();

  static final instance = PusherService();
  static const _key = "962f5eb83d88a7252e0e";
  static const _cluster = "ap2";

  late PusherChannelsFlutter pusher;
  late PusherChannel campusBroadcastChannel;
  late PusherChannel personalChannel;

  final _repository = SharedRepository();

  static Future<PusherService> init() async {
    instance.pusher = PusherChannelsFlutter.getInstance();

    try {
      await instance.pusher.init(
        apiKey: _key,
        cluster: _cluster,
        onEvent: instance.onEvent,
        onError: instance.onError,
        onConnectionStateChange: instance.onConnectionStateChange,
        onSubscriptionSucceeded: instance.onSubscriptionSucceeded,
        onSubscriptionError: instance.onSubscriptionError,
        onDecryptionFailure: instance.onDecryptionFailure,
        onMemberAdded: instance.onMemberAdded,
        onMemberRemoved: instance.onMemberRemoved,
        onAuthorizer: instance.onAuthorizer,
      );
      // Connect first before subscribing
      await instance.pusher.connect();

      // TODO
      /*  
        private-user.{user_id}  // subscribe private pusher in the personal notification
        
      */
    } catch (e) {
      debugPrint("Pusher Service Error: $e");
    }
    return instance;
  }

  void onEvent(PusherEvent event) {
    debugPrint("onEvent: $event");
    if (event.eventName == "violation.created") {}
  }

  void onError(String message, int? code, dynamic error) {
    debugPrint("onError: $message code: $code exception: $error");
  }

  void onConnectionStateChange(String currentState, String previousState) {
    debugPrint(
      "onConnectionStateChange: $currentState privateState: $previousState",
    );
  }

  void onSubscriptionSucceeded(String channelName, dynamic data) {
    debugPrint("onSubscriptionSucceeded: $channelName data: $data");
  }

  void onSubscriptionError(String message, dynamic error) {
    debugPrint("onSubscriptionError: $message exception: $error");
  }

  void onDecryptionFailure(String event, String reason) {
    debugPrint("onDecryptionFailure: $event reason: $reason");
  }

  void onMemberAdded(String channelName, PusherMember member) {
    debugPrint("onMemberAdded: $channelName member: $member");
  }

  void onMemberRemoved(String channelName, PusherMember member) {
    debugPrint("onMemberRemoved: $channelName member: $member");
  }

  dynamic onAuthorizer(
    String channelName,
    String socketId,
    dynamic options,
  ) async {
    final result =
        await _repository
            .authorizePusher(
              channelName: channelName,
              socketId: socketId,
              options: options,
            )
            .run();
    return result.fold(
      (failure) =>
          throw Exception(
            "Pusher Service (onAuthorizer): ${failure.toString()}",
          ),
      (data) => data,
    );
  }
}
