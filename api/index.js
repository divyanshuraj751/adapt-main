import cors from "cors";
import dotenv from "dotenv";
import express from "express";
import { connectDatabase } from "../server/src/config/db.js";
import { authRouter } from "../server/src/routes/auth.js";
import { noteRouter } from "../server/src/routes/notes.js";
import { reportRouter } from "../server/src/routes/reports.js";
import { subjectRouter } from "../server/src/routes/subjects.js";
import { testRouter } from "../server/src/routes/tests.js";

dotenv.config();

const app = express();

/* ── Allow the Vercel frontend + localhost during dev ── */
const allowedOrigins = [
  process.env.CLIENT_URL,
  "http://localhost:5173",
  "http://localhost:3000"
].filter(Boolean);

app.use(
  cors({
    origin(origin, cb) {
      // Allow server-to-server (no origin) and listed origins
      if (!origin || allowedOrigins.some((o) => origin.startsWith(o))) {
        return cb(null, true);
      }
      cb(null, true); // be permissive on Vercel preview URLs
    },
    credentials: true
  })
);

app.use(express.json({ limit: "2mb" }));

/* ── Cache the DB connection across warm invocations ── */
let dbConnected = false;
app.use(async (_req, _res, next) => {
  if (!dbConnected) {
    await connectDatabase();
    dbConnected = true;
  }
  next();
});

/* ── Routes ── */
app.get("/api/health", (_req, res) => {
  res.json({ ok: true, service: "adapt-api" });
});

app.use("/api/auth", authRouter);
app.use("/api/subjects", subjectRouter);
app.use("/api/notes", noteRouter);
app.use("/api/tests", testRouter);
app.use("/api/reports", reportRouter);

app.use((req, res) => {
  res.status(404).json({ message: `Route not found: ${req.method} ${req.originalUrl}` });
});

app.use((error, _req, res, _next) => {
  console.error(error);
  res.status(error.statusCode || 500).json({
    message: error.message || "Something went wrong"
  });
});

export default app;
