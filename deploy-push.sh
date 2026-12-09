#!/bin/bash
# Jalankan di Google Cloud Shell (shell.cloud.google.com). Ganti ID_PROJECT_ANDA dulu.
PROJECT=ID_PROJECT_ANDA
mkdir -p siskom/functions && cd siskom
cat > firebase.json <<'EOF'
{"functions": {"source": "functions"}}
EOF
cat > functions/package.json <<'EOF'
{
  "name": "siskom-functions",
  "main": "index.js",
  "engines": { "node": "20" },
  "dependencies": {
    "firebase-admin": "^12.0.0",
    "firebase-functions": "^5.0.0"
  }
}

EOF
cat > functions/index.js <<'EOF'
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const admin = require('firebase-admin');
admin.initializeApp();

exports.pushOnEvent = onDocumentCreated('events/{id}', async (event) => {
  let ev;
  try { ev = JSON.parse(event.data.data().json); } catch (e) { return; }
  const db = admin.firestore();
  await db.doc('siskom/pushstatus').set({ ts: Date.now() }, { merge: true });
  let allow = null, title, body, tag, chatId = '';
  if (ev.kind === 'chat') {
    const c = (await db.doc('chats/' + ev.chatId).get()).data();
    if (!c) return;
    allow = new Set(c.members || []);
    title = c.isGroup ? c.name : ev.senderName;
    body = (c.isGroup ? ev.senderName + ': ' : '') + (ev.text || '📎 Media');
    tag = 'siskom-chat-' + ev.chatId; chatId = ev.chatId;
  } else if (ev.kind === 'announce') {
    title = '📢 PENGUMUMAN (' + ev.senderName + ')'; body = ev.text || ''; tag = 'siskom-announce';
  } else if (ev.kind === 'call') {
    title = '🚨 Panggilan Siaga: ' + ev.callerName; body = ev.note || ''; tag = 'siskom-call';
    if (ev.targetId && ev.targetId !== 'ALL') allow = new Set([ev.targetId]);
  } else return;

  const sender = ev.senderId || ev.callerId;
  const snap = await db.collection('tokens').get();
  const tokens = [];
  snap.forEach(d => {
    const t = d.data();
    if (t.uid === sender || (allow && !allow.has(t.uid))) return;
    tokens.push(t.token);
  });
  if (!tokens.length) return;
  const res = await admin.messaging().sendEachForMulticast({
    tokens,
    data: { title: String(title), body: String(body).slice(0, 200), tag, chatId, kind: ev.kind },
    android: { priority: 'high' },
    webpush: { headers: { Urgency: 'high', TTL: '3600' } }
  });
  await db.doc('siskom/pushstatus').set({ ts: Date.now(), sent: res.successCount, failed: res.failureCount }, { merge: true });
  await Promise.all(res.responses.map((r, i) =>
    !r.success && /not-registered|invalid-registration/.test((r.error && r.error.code) || '')
      ? db.collection('tokens').doc(tokens[i].slice(-40)).delete() : null));
});
EOF
(cd functions && npm install --silent)
firebase login --no-localhost
firebase deploy --only functions --project $PROJECT
