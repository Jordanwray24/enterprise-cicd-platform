const express = require("express");

const app = express();

const PORT = process.env.PORT || 3000;

app.get("/", (req, res) => {

  res.json({

    message: "Enterprise CI/CD Platform is running",

    status: "healthy",

    service: "node-api",

    version: "1.0.0"

  });

});

app.get("/health", (req, res) => {

  res.status(200).json({

    status: "ok"

  });

});

app.listen(PORT, () => {

  console.log(`Server running on port ${PORT}`);

});
v