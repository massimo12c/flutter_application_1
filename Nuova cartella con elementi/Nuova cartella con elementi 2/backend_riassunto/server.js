const express = require("express");
const cors = require("cors");
const OpenAI = require("openai");
require("dotenv").config();

const app = express();
app.use(cors());
app.use(express.json());

const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
});

app.post("/riassunto", async (req, res) => {
  try {
    const { argomento } = req.body;

    if (!argomento || !argomento.trim()) {
      return res.status(400).json({ error: "Argomento mancante" });
    }

    const completion = await client.chat.completions.create({
      model: "gpt-4.1-mini",
      messages: [
        {
          role: "system",
          content: "Spiega in modo semplice e completo in italiano."
        },
        {
          role: "user",
          content: argomento
        }
      ],
    });

    res.json({
      risposta: completion.choices[0].message.content,
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Errore server" });
  }
});

app.listen(3000, () => {
  console.log("Server attivo su http://localhost:3000");
});
