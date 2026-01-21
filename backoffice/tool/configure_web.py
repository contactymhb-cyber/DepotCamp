#!/usr/bin/env python3
"""
Configure Firebase environment for Flutter web
Usage: python3 configure_web.py dev|prod
"""

import sys
import os

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 configure_web.py dev|prod")
        sys.exit(1)
    
    env = sys.argv[1]
    
    configs = {
        'dev': {
            'FIREBASE_API_KEY': 'AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE',
            'FIREBASE_AUTH_DOMAIN': 'depot-camp---dev.firebaseapp.com',
            'FIREBASE_PROJECT_ID': 'depot-camp---dev',
            'FIREBASE_STORAGE_BUCKET': 'depot-camp---dev.firebasestorage.app',
            'FIREBASE_MESSAGING_SENDER_ID': '822593962911',
            'FIREBASE_APP_ID': '1:822593962911:web:38c65ca43ee0a354c1b3aa',
            'FIREBASE_MEASUREMENT_ID': 'G-PSFK32JBP7',
            'VAPID_KEY': 'BH_Puao_YvG0fsVan99jMZtLMTB-utQg0Y0QdUKXzyGfvilWO7j2KWzDl_LMVIW6wgUNA8DAuLchY1vj4DtKQ6w',
        },
        'prod': {
            'FIREBASE_API_KEY': 'AIzaSyBDPQdbskttEh6rTBftHagbVNsnd6QEBnM',
            'FIREBASE_AUTH_DOMAIN': 'depotcamp-prod.firebaseapp.com',
            'FIREBASE_PROJECT_ID': 'depotcamp-prod',
            'FIREBASE_STORAGE_BUCKET': 'depotcamp-prod.firebasestorage.app',
            'FIREBASE_MESSAGING_SENDER_ID': '479050043463',
            'FIREBASE_APP_ID': '1:479050043463:web:800c98124fb2a04d2de162',
            'FIREBASE_MEASUREMENT_ID': 'G-BSZZNS0XCK',
            'VAPID_KEY': 'BDDNQVUiYU2DWoN4QUS9zo5BoRwVBX2PhFP5V1Ed_o0UUW2OH7iBtmzAlM15SkaP0YZBrX2092YlwPBOc4rxE_A',
        }
    }
    
    if env not in configs:
        print(f"Invalid environment '{env}'. Use 'dev' or 'prod'")
        sys.exit(1)
    
    config = configs[env]
    print(f"Configuring for {env} environment...")
    
    # Process index.html
    try:
        with open('web/templates/index.html.template', 'r') as f:
            content = f.read()
        
        for key, value in config.items():
            content = content.replace(f'{{{{{key}}}}}', value)
        
        with open('web/index.html', 'w') as f:
            f.write(content)
        print("✓ index.html configured")
    except FileNotFoundError:
        print("✗ web/templates/index.html.template not found")
    
    # Process firebase-messaging-sw.js
    try:
        with open('web/templates/firebase-messaging-sw.js.template', 'r') as f:
            content = f.read()
        
        for key, value in config.items():
            content = content.replace(f'{{{{{key}}}}}', value)
        
        with open('web/firebase-messaging-sw.js', 'w') as f:
            f.write(content)
        print("✓ firebase-messaging-sw.js configured")
    except FileNotFoundError:
        print("✗ web/templates/firebase-messaging-sw.js.template not found")
    
    print(f"\nConfiguration complete for {env}!")
    print(f"You can now run:")
    print(f"  flutter run -d chrome --target=lib/main_{env}.dart")
    print(f"Or build with:")
    print(f"  flutter build web --release --target=lib/main_{env}.dart")

if __name__ == '__main__':
    main()
