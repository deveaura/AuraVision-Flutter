class AppPreferences {
  static const isDarkMode = 'is_dark_mode';
  static const notificationSound = 'notification_sound';

  static const allowedList = [isDarkMode, notificationSound];
}

class EncryptedPreferences {
  static const tokens = 'tokens';
  static const userCredentials = 'user_credentials';
  static const rsaPrivateKey = 'rsa_private_key';
  static const rsaPublicKey = 'rsa_public_key';
  static const aesKey = 'aes_key';
}
