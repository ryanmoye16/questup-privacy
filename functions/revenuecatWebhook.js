/**
 * RevenueCat Webhook Cloud Function for QuestUp
 *
 * Receives RevenueCat webhook events and writes premium status to the
 * user's Firestore document. The Firestore rules block client writes to
 * `premium`, `premiumPurchaseType`, and `premiumSince` fields — this
 * server-side function is the only way to update those fields.
 *
 * Setup:
 * 1. Deploy this function: `firebase deploy --only functions`
 * 2. In RevenueCat Dashboard → Project Settings → Webhooks:
 *    - URL: https://<region>-<project-id>.cloudfunctions.net/revenuecatWebhook
 *    - Authorization header: set a shared secret and add it to Firebase env:
 *      `firebase functions:secrets:set REVENUECAT_WEBHOOK_SECRET`
 *
 * The function verifies the webhook signature, extracts the app user ID
 * (which is the Firebase UID), and writes premium status to Firestore.
 */

const { onCall, onRequest } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

initializeApp();
const db = getFirestore();

/**
 * Handle RevenueCat webhook events.
 *
 * RevenueCat sends POST requests with event data when purchases are made,
 * restored, or refunded. The event body contains:
 * - event.type: "INITIAL_PURCHASE" | "RENEWAL" | "PRODUCT_CHANGE" | etc.
 * - event.app_user_id: the Firebase UID
 * - event.entitlement_id: should match "QuestUp Pro"
 * - event.store: "PLAY_STORE" | "APP_STORE" | "STRIPE" | etc.
 *
 * For non-renewing events (refund, cancellation), premium is set to false.
 * For purchasing/renewal events with the QuestUp Pro entitlement, premium
 * is set to true.
 */
exports.revenuecatWebhook = onRequest(
  { secrets: ["REVENUECAT_WEBHOOK_SECRET"] },
  async (req, res) => {
    // Verify authorization header
    const authHeader = req.get("Authorization");
    const expectedSecret = process.env.REVENUECAT_WEBHOOK_SECRET;

    if (!expectedSecret || authHeader !== `Bearer ${expectedSecret}`) {
      console.error("Unauthorized webhook request");
      return res.status(401).json({ error: "Unauthorized" });
    }

    // Parse the event body
    const { event } = req.body;

    if (!event || !event.app_user_id) {
      console.error("Invalid webhook payload: missing event or app_user_id");
      return res.status(400).json({ error: "Invalid payload" });
    }

    const uid = event.app_user_id;
    const entitlementId = event.entitlement_id || "";
    const eventType = event.type || "";

    // Determine premium status based on event type
    const isPremium =
      entitlementId === "QuestUp Pro" &&
      !["REFUND", "CANCELLATION", "EXPIRATION", "BILLING_ISSUE_DETECTED"].includes(eventType);

    const purchaseType = event.store || "unknown";
    const now = new Date().toISOString();

    try {
      // Write premium status to the user's Firestore document
      // These fields are server-write-only per firestore.rules
      await db.collection("users").doc(uid).set(
        {
          premium: isPremium,
          premiumPurchaseType: purchaseType,
          premiumSince: isPremium ? now : null,
          premiumUpdatedAt: db.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      console.log(`Updated premium status for ${uid}: premium=${isPremium}, type=${purchaseType}`);
      return res.status(200).json({ success: true });
    } catch (error) {
      console.error(`Failed to update premium for ${uid}:`, error);
      return res.status(500).json({ error: "Internal error" });
    }
  }
);