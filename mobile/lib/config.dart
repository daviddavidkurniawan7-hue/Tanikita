
import 'package:flutter/foundation.dart' show kIsWeb;
 
// Alamat api.php di MAMP.
// - Web (Chrome)       : localhost
// - Emulator Android   : 10.0.2.2 (alamat "komputer saya" dari dalam emulator)
// - HP asli            : ganti dengan IP laptop, mis. 192.168.1.10
const String _jalur = '/tanikitauas/api.php';
final String baseUrl = kIsWeb ? 'http://localhost$_jalur' : 'http://10.0.2.2$_jalur';
 