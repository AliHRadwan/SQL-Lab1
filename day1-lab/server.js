import express from "express";
import session from "express-session";
import mysql from "mysql2/promise";
import dotenv from "dotenv"
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

dotenv.config();
const app = express();
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, "public")));

app.use(
  session({
    secret: "ali@testSQL",
    resave: false,
    saveUninitialized: false,
    cookie: { maxAge: 1000 * 60 * 15 },
  })
);

app.post("/login", async (req, res) => {
  const { user, password } = req.body;

  if (user === process.env.DATABASE_USER && password === process.env.DATABASE_PASS) {
    req.session.loggedIn = true;
    req.session.username = user;

    console.log("Login successfully");
    res.redirect("/databases.html");

  } else {
    res.status(401).json({ "error": "Wrong Password or username" });
  }
});

app.get("/databases", async (req, res) => {
  if (!req.session.loggedIn) {
    res.status(401).json({ error: "You are not logged in" });
  }

  try {
    const dbConnection = await mysql.createConnection({
      host: process.env.HOST,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASS,
    });

    const [databases] = await dbConnection.query("SHOW DATABASES;");
    const [users] = await dbConnection.query("SELECT User FROM mysql.user;")

    await dbConnection.end();

    res.status(200).json({ databases: databases, users: users });
  } catch (err) {
    console.log("Something went wrong");
    res.status(500).json({ error: "Connection failed", message: err.message });
  }
});

app.post("/create-database", async (req, res) => {
  if (!req.session.loggedIn) {
    res.status(401).json({ error: "You are not logged in" });
  }

  const { dbName } = req.body;
  if (!dbName) {
    return res.status(400).json({ error: "Database name is required" });
  }

  try {
    const dbConnection = await mysql.createConnection({
      host: process.env.HOST,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASS,
    });

    await dbConnection.query("CREATE DATABASE ??;", [dbName]);
    await dbConnection.end();

    console.log("Database created successfully");
    res.redirect("/databases.html");

  } catch (err) {
    console.log("Error creating database:", err.message);
    res.status(500).json({ error: "Failed to create database", message: err.message });
  }
});

app.post("/create-user", async (req, res) => {
  if (!req.session.loggedIn) {
    return res.status(401).json({ error: "You are not logged in" });
  }

  const { username, password, database } = req.body;
  if (!username || !password || !database) {
    return res.status(400).json({ error: "All fields are required" });
  }

  let dbConnection;
  try {
    dbConnection = await mysql.createConnection({
      host: process.env.HOST,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASS,
    });

    await dbConnection.query("CREATE USER ?@'localhost' IDENTIFIED BY ?;", [username, password]);
    await dbConnection.query("GRANT ALL PRIVILEGES ON ??.* TO ?@'localhost';", [database, username]);
    
    await dbConnection.query("FLUSH PRIVILEGES;");
    await dbConnection.end();

    console.log("User created");
    res.redirect("/databases.html");

  } catch (err) {
    console.log("Error creating user:", err.message);
    res.status(500).json({ error: "Failed to create user", message: err.message });
  }
});

app.post("/create-table", async (req, res) => {
  if (!req.session.loggedIn) {
    return res.status(401).json({ error: "You are not logged in" });
  }

  const { databaseName, tableName, columns } = req.body;
  if (!databaseName || !tableName || !columns) {
    return res.status(400).json({ error: "All fields are required" });
  }

  let dbConnection;
  try {
    dbConnection = await mysql.createConnection({
      host: process.env.HOST,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASS,
    });

    await dbConnection.query("USE ??;", [databaseName]);
    const createTableQuery = `CREATE TABLE ?? (${columns})`;

    await dbConnection.query(createTableQuery, [tableName]);
    await dbConnection.end();

    console.log("Table created");
    res.redirect("/databases.html");

  } catch (err) {
    console.log("Error creating table:", err.message);
    res.status(500).json({ error: "Failed to create table", message: err.message });
  }
});

app.listen(process.env.PORT, () => {
  console.log(`Server running on ${process.env.SERVER}:${process.env.PORT}`);
});