// Server entry point
//express
const express = require("express");
const cors = require("cors");
require("dotenv").config();


//cloudinary
const cloudinary = require("cloudinary").v2;
cloudinary.config({
  cloud_name:
    process.env.CLOUDINARY_CLOUD_NAME,

  api_key:
    process.env.CLOUDINARY_API_KEY,

  api_secret:
    process.env.CLOUDINARY_API_SECRET,
});
//multer
const multer = require("multer");
const {
  CloudinaryStorage,
} = require(
  "multer-storage-cloudinary"
);

const storage =
  new CloudinaryStorage({
    cloudinary,
    params: {
      folder: "infratrack",
      allowed_formats: [
        "jpg",
        "jpeg",
        "png",
      ],
    },
  });

const upload = multer({
  storage,
});



//mongoose
const mongoose = require("mongoose");
const Task = require("./models/Task");


const app = express();

mongoose
  .connect(process.env.MONGO_URI)
  .then(() => {
    console.log("MongoDB Connected");
  })
  .catch((err) => {
    console.log(err);
  });


app.use(cors());
app.use(express.json());

app.get("/api/tasks", async (req, res) => {
  try {

    const tasks =
      await Task.find();

    res.json(tasks);

  } catch (error) {

    res.status(500).json({
      message:
        "Failed to fetch tasks",
    });
  }
});

app.post("/api/tasks", async (req, res) => {

  try {

    const task =
      await Task.create({
        title: req.body.title,
        description:
          req.body.description,
        priority:
          req.body.priority,
        dueDate:
          req.body.dueDate,
      });

    res.status(201).json(task);

  } catch (error) {

    res.status(500).json({
      message:
        "Failed to create task",
    });
  }
});

app.patch("/api/tasks/:id", async (req, res) => {

  try {

    const updatedTask =
      await Task.findByIdAndUpdate(
        req.params.id,
        {
          completed:
            req.body.completed,
        },
        {
          new: true,
        }
      );

    res.json(updatedTask);

  } catch (error) {

    res.status(500).json({
      message:
        "Failed to update task",
    });
  }
});

app.patch("/api/tasks/:id/photo",async (req, res) => {
    try {

      const updatedTask =
          await Task.findByIdAndUpdate(

        req.params.id,

        {
          imagePath:
              req.body.imagePath,
        },

        {
          new: true,
        },
      );

      res.json(
        updatedTask,
      );

    } catch (error) {

      res.status(500).json({
        error:
          error.message,
      });
    }
  },
);

app.post("/api/upload",upload.single("image"),
  async (req, res) => {
    try {
      res.json({
        imageUrl: req.file.path,
      });
    } catch (error) {
      res.status(500).json({
        error: error.message,
      });
    }
  }
);

const PORT = 8000;

app.listen(PORT, () => {
  console.log(
    `Server running on port ${PORT}`
  );
});
