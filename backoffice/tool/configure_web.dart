import 'dart:io';
// Firebase configuration tool for Flutter web multi-environment setup
// Usage: dart tool/configure_web.dart dev|prod
//ignore_for_file: avoid_print

void main(List<String> arguments) async {
  if (arguments.isEmpty) {
    print('Usage: dart tool/configure_web.dart dev|prod');
    exit(1);
  }

  final String environment = arguments[0];
  final Map<String, Map<String, String>> configs = {
    'dev': {
      'FIREBASE_API_KEY': 'AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE',
      'FIREBASE_AUTH_DOMAIN': 'depot-camp---dev.firebaseapp.com',
      'FIREBASE_PROJECT_ID': 'depot-camp---dev',
      'FIREBASE_STORAGE_BUCKET': 'depot-camp---dev.firebasestorage.app',
      'FIREBASE_MESSAGING_SENDER_ID': '822593962911',
      'FIREBASE_APP_ID': '1:822593962911:web:38c65ca43ee0a354c1b3aa',
      'FIREBASE_MEASUREMENT_ID': 'G-PSFK32JBP7',
    },
    'prod': {
      'FIREBASE_API_KEY': 'AIzaSyBDPQdbskttEh6rTBftHagbVNsnd6QEBnM',
      'FIREBASE_AUTH_DOMAIN': 'depotcamp-prod.firebaseapp.com',
      'FIREBASE_PROJECT_ID': 'depotcamp-prod',
      'FIREBASE_STORAGE_BUCKET': 'depotcamp-prod.firebasestorage.app',
      'FIREBASE_MESSAGING_SENDER_ID': '479050043463',
      'FIREBASE_APP_ID': '1:479050043463:web:800c98124fb2a04d2de162',
      'FIREBASE_MEASUREMENT_ID': 'G-BSZZNS0XCK',
    },
  };

  if (!configs.containsKey(environment)) {
    print('Invalid environment. Use "dev" or "prod"');
    exit(1);
  }

  final Map<String, String> config = configs[environment]!;
  
  print('Configuring for $environment environment...');

  // Process index.html
  final File indexTemplate = File('web/templates/index.html.template');
  if (await indexTemplate.exists()) {
    String indexContent = await indexTemplate.readAsString();
    config.forEach((key, value) {
      indexContent = indexContent.replaceAll('{{$key}}', value);
    });
    await File('web/index.html').writeAsString(indexContent);
    print('✓ index.html configured');
  } else {
    print('✗ web/templates/index.html.template not found');
  }

  // Process firebase-messaging-sw.js
  final File swTemplate = File('web/templates/firebase-messaging-sw.js.template');
  if (await swTemplate.exists()) {
    String swContent = await swTemplate.readAsString();
    config.forEach((key, value) {
      swContent = swContent.replaceAll('{{$key}}', value);
    });
    await File('web/firebase-messaging-sw.js').writeAsString(swContent);
    print('✓ firebase-messaging-sw.js configured');
  } else {
    print('✗ web/templates/firebase-messaging-sw.js.template not found');
  }

  print('\nConfiguration complete for $environment!');
  print('You can now run:');
  print('  flutter run -d chrome --target=lib/main_$environment.dart');
  print('Or build with:');
  print('  flutter build web --release --target=lib/main_$environment.dart');
}
