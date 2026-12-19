const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();

// Jab bhi kisi user ke 'notifications' sub-collection mein naya document
// bane (jaise message aaye ya donor request ho), ye function khud chalta
// hai aur us user ke device par asal push notification bhejta hai.
exports.sendNotificationPush = onDocumentCreated(
  "users/{uid}/notifications/{notifId}",
  async (event) => {
    const notifData = event.data.data();
    const uid = event.params.uid;

    const userDoc = await admin.firestore().collection("users").doc(uid).get();
    const fcmToken = userDoc.data()?.fcmToken;

    if (!fcmToken) {
      console.log(`User ${uid} ka FCM token nahi mila — push skip.`);
      return;
    }

    const message = {
      token: fcmToken,
      notification: {
        title: notifData.title || "LifeLink",
        body: notifData.body || "",
      },
      android: {
        notification: {
          channelId: "lifelink_channel",
        },
      },
    };

    try {
      await admin.messaging().send(message);
      console.log(`Push bhej di user ${uid} ko.`);
    } catch (err) {
      console.error("Push bhejne mein error:", err);
    }
  }
);