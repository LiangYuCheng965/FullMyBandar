const admin = require("firebase-admin");

admin.initializeApp({
  projectId: "planning-with-ai-f61ff"
});

const db = admin.firestore();

const zones = ["DBKL", "MBPJ", "MBSJ", "MBSA", "MPAJ"];
const priorities = ["Low", "Medium", "High", "Urgent"];
const statuses = ["Pending", "In Progress", "Resolved"];
const categories = ["Road", "Drainage", "Streetlight", "Garbage"];

function randomFrom(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

function randomLat() {
  return 3.0 + Math.random() * 0.2;
}

function randomLng() {
  return 101.5 + Math.random() * 0.3;
}

async function seedReports() {
  for (let i = 0; i < 20; i++) {
    await db.collection("reports").add({
      categoryMain: randomFrom(categories),
      categorySub: "Auto Generated",
      zone: randomFrom(zones),
      priority: randomFrom(priorities),
      status: randomFrom(statuses),
      assignedOfficer: "Auto Officer",
      lat: randomLat(),
      lng: randomLng(),
      approvedReason: "AI detected road issue",
      imageUrl: "seed-image",
      submittedDate: new Date().toISOString().split("T")[0],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`Inserted report ${i + 1}`);
  }

  console.log("Seeding complete!");
  process.exit();
}

seedReports();