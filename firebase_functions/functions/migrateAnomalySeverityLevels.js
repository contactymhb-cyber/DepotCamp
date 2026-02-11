/**
 * Firestore Migration Script: Add severityLevel to existing anomalies
 *
 * This script updates all existing anomaly documents to include
 * a severityLevel field with default value "mineur"
 *
 * Usage:
 * 1. Deploy this as a Cloud Function or run locally with Firebase Admin SDK
 * 2. Call the function once to migrate all existing data
 * 3. After successful migration, this function can be removed
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Initialize admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

exports.migrateAnomalySeverityLevels =
functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow POST requests
  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    console.log("🔄 Starting migration: Adding severityLevel to anomalies...");

    // Get all anomalies that don't have severityLevel field
    const anomaliesSnapshot = await db
        .collection("anomalies")
        .get();

    if (anomaliesSnapshot.empty) {
      console.log("ℹ️ No anomalies found in database");
      return res.status(200).json({
        success: "Migration completed",
        message: "No anomalies to migrate",
        updatedCount: 0,
        skippedCount: 0,
      });
    }

    let updatedCount = 0;
    let skippedCount = 0;
    const batchSize = 500; // Firestore batch limit
    let batch = db.batch();
    let operationCount = 0;

    for (const doc of anomaliesSnapshot.docs) {
      const data = doc.data();

      // Skip if severityLevel already exists
      if (data.severityLevel) {
        skippedCount++;
        console.log(
            `⏭️ Skipping ${doc.id} - already has ` +
            `severityLevel: ${data.severityLevel}`);
        continue;
      }

      // Add severityLevel field with default value "mineur"
      batch.update(doc.ref, {
        severityLevel: "mineur",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      updatedCount++;
      operationCount++;

      // Commit batch if we reach the limit
      if (operationCount >= batchSize) {
        await batch.commit();
        console.log(`✅ Batch committed: ${operationCount} updates`);
        batch = db.batch();
        operationCount = 0;
      }
    }

    // Commit remaining operations
    if (operationCount > 0) {
      await batch.commit();
      console.log(`✅ Final batch committed: ${operationCount} updates`);
    }

    const totalProcessed = updatedCount + skippedCount;
    console.log(`✅ Migration completed successfully!`);
    console.log(`   Total anomalies processed: ${totalProcessed}`);
    console.log(`   Updated with severityLevel: ${updatedCount}`);
    console.log(`   Already had severityLevel: ${skippedCount}`);

    return res.status(200).json({
      success: "Migration completed successfully",
      totalProcessed: totalProcessed,
      updatedCount: updatedCount,
      skippedCount: skippedCount,
      message: `${updatedCount} anomalies updated with ` +
        `default severity "mineur"`,
    });
  } catch (error) {
    console.error("❌ Error in migration:", error);
    return res.status(500).json({
      error: "Migration failed",
      details: error.message,
    });
  }
});

/**
 * Alternative: One-time script for local execution
 *
 * To run this locally:
 * 1. Install Firebase Admin SDK
 * 2. Initialize with service account credentials
 * 3. Run: node migrateAnomalySeverityLevels.js
 * @return {Promise<void>} Promise that resolves when migration completes
 */
// eslint-disable-next-line no-unused-vars, require-jsdoc
async function runMigrationLocally() {
  try {
    // Uncomment and configure if running locally
    // const serviceAccount = require("./serviceAccountKey.json");
    // admin.initializeApp({
    //   credential: admin.credential.cert(serviceAccount)
    // });

    console.log("🔄 Starting local migration...");

    const db = admin.firestore();
    const anomaliesSnapshot = await db.collection("anomalies").get();

    if (anomaliesSnapshot.empty) {
      console.log("ℹ️ No anomalies found");
      return;
    }

    let updatedCount = 0;
    let skippedCount = 0;
    const batchSize = 500;
    let batch = db.batch();
    let operationCount = 0;

    for (const doc of anomaliesSnapshot.docs) {
      const data = doc.data();

      if (data.severityLevel) {
        skippedCount++;
        continue;
      }

      batch.update(doc.ref, {
        severityLevel: "mineur",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      updatedCount++;
      operationCount++;

      if (operationCount >= batchSize) {
        await batch.commit();
        console.log(`✅ Batch committed: ${operationCount} updates`);
        batch = db.batch();
        operationCount = 0;
      }
    }

    if (operationCount > 0) {
      await batch.commit();
      console.log(`✅ Final batch committed: ${operationCount} updates`);
    }

    console.log(`✅ Local migration completed!`);
    console.log(`   Updated: ${updatedCount}`);
    console.log(`   Skipped: ${skippedCount}`);
  } catch (error) {
    console.error("❌ Local migration failed:", error);
  }
}

// Uncomment to run locally
// runMigrationLocally();
