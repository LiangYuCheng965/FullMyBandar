const { onRequest } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const { VertexAI } = require("@google-cloud/vertexai");

admin.initializeApp();

/* ================= VERTEX INIT ================= */

const vertexAI = new VertexAI({
  project: "planning-with-ai-f61ff",   // <-- keep your project id here
  location: "us-central1",
});

const model = vertexAI.getGenerativeModel({
  model: "gemini-1.5-flash-001",   // try this exact version
});

/* ================= TEXT TEST FUNCTION ================= */

exports.testVertexText = onRequest(async (req, res) => {
  try {

    const result = await model.generateContent({
      contents: [
        {
          role: "user",
          parts: [
            { text: "Return STRICT JSON with message hello world." }
          ]
        }
      ]
    });

    const response = await result.response;
    const text = response.candidates[0].content.parts[0].text;

    res.status(200).send({
      success: true,
      rawResponse: text
    });

  } catch (error) {
    res.status(500).send({
      success: false,
      error: error.message
    });
  }
});