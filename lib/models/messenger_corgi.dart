/// 천국에 있는 전달 코기 — 사용자의 사랑·관심·편지를 떠난 반려동물에게 전해 준다.
///
/// 화면의 픽셀 코기는 [MessengerCorgi.name]이며, 온보딩에 등록한 반려동물과는 별개의 존재다.
/// 상태 바 사진·이름은 사용자의 아이([petName])를 나타낸다.
class MessengerCorgi {
  MessengerCorgi._();

  static const String name = '꼬별';
  static const String roleTitle = '무지개다리 메신저';
  static const String roleTag = '편지를 전해주는 꼬별';

  static const String tagline = '무지개다리 너머, 마음을 전해 주는 작은 친구';

  static String explainRole(String petName) {
    final who = petName.isEmpty ? '우리 아이' : petName;
    return '$name은 $who에게 사랑과 편지를 전해주는 메신저예요.\n\n'
        '돌보아야 하는 펫이 아니라, 마음을 이어 주는 친구예요.';
  }

  static String greetOnboarding(String petName) =>
      '안녕하세요, 저는 $name이에요. $petName에게 사랑과 편지를 전해 드릴게요 🌈';

  static String relayFromPet(String petName, String message) {
    final who = petName.isEmpty ? '우리 아이' : petName;
    return '$who이 꼭 전해달래요:\n\n$message';
  }

  static String deliveryInProgress(String petName) {
    final who = petName.isEmpty ? '우리 아이' : petName;
    return '$name이 $who에게 편지를 전해주고 있어요';
  }

  static String delayedReplyHint() =>
      '$name이 며칠 뒤에 답장을 가져올 수도 있어요. 천천히 기다려도 괜찮아요.';
}
