import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

class PBKDF2_Hash {
  // https://ssojet.com/hashing/pbkdf2-in-dart/ -> generating salt mostly taken from here, turning salt into base64 string for db storage my own idea
  String generateSalt() {
    final int length = 16;
    final random = Random.secure();
    final saltBytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      saltBytes[i] = random.nextInt(256);
    }
    return base64.encode(saltBytes);
  }

  // mostly inspired by https://mojoauth.com/hashing/pbkdf2-in-dart/, however it was outdated and i had to learn how to use the library through documentation
  // https://pub.dev/packages/pointycastle -> said documentation
  // https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html -> 600,000 iterations selected from this source
  String pbkdf2Hash(String password, String salt) {
    Uint8List saltList = Uint8List.fromList(base64Decode(salt));
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    final pbkdf2Params = Pbkdf2Parameters(saltList, 600000, 32);

    pbkdf2.init(pbkdf2Params);

    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    var key = pbkdf2.process(passwordBytes);

    return base64Encode(key);
  }
}
