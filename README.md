# SISKOM + Firebase
1. Firebase Console > buat project > Build > Firestore Database (mode produksi) dan Authentication > Sign-in method > aktifkan "Anonymous".
2. Project settings > Your apps > Web (</>) > salin config ke FIREBASE_CONFIG di index.html.
3. Tempel isi firestore.rules di Firestore > Rules, lalu Publish.
4. Deploy: `npm i -g firebase-tools && firebase login && firebase init hosting (public: .) && firebase deploy`.
5. Buka URL di HP (Chrome) > menu > "Instal aplikasi". Akan terbuka layar penuh seperti APK.
Akun bawaan (sandi 123): Kenzo (owner), ANGTA, Ahmad, Reza. Segera ganti sandinya lewat menu Owner.
