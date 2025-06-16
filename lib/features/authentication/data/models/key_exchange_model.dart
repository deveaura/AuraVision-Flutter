import 'dart:convert';

class KeyExchangeModel {
  final String encryptedAesKey;

  KeyExchangeModel({required this.encryptedAesKey});

  KeyExchangeModel copyWith({String? encryptedAesKey}) => KeyExchangeModel(
    encryptedAesKey: encryptedAesKey ?? this.encryptedAesKey,
  );

  factory KeyExchangeModel.fromJson(String str) =>
      KeyExchangeModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory KeyExchangeModel.fromMap(Map<String, dynamic> json) =>
      KeyExchangeModel(encryptedAesKey: json["encrypted_aes_key"]);

  Map<String, dynamic> toMap() => {"encrypted_aes_key": encryptedAesKey};
}
