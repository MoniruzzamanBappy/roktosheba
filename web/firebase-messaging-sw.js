// Firebase Cloud Messaging service worker for Flutter web.
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyBkddHI6gLknHU9sVY2_JkUEw5EimQjXzs',
  authDomain: 'roktosheba-29a8c.firebaseapp.com',
  projectId: 'roktosheba-29a8c',
  storageBucket: 'roktosheba-29a8c.firebasestorage.app',
  messagingSenderId: '207602377162',
  appId: '1:207602377162:android:636fc098d7e629724def33',
});

firebase.messaging();
