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
//jwt
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");



//mongoose
const mongoose = require("mongoose");
const Task = require("./models/Task");
const User = require("./models/User");


const auth =
    require(
      "./middleware/auth",
    );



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

app.get("/api/tasks",auth, async (req, res) => {
  try {

    const tasks =
      await Task.find({
        userId:
          req.user.userId,
      });

    res.json(tasks);

  } catch (error) {

    res.status(500).json({
      message:
        "Failed to fetch tasks",
    });
  }
});

app.post("/api/tasks",auth, async (req, res) => {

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
        userId:
          req.user.userId,
      });

    res.status(201).json(task);

  } catch (error) {

    res.status(500).json({
      message:
        "Failed to create task",
    });
  }
});
app.delete(
  "/api/tasks/:id",auth,

  async (req, res) => {

    try {

      await Task.findOneAndDelete({
        _id: req.params.id,
        userId: req.user.userId,
      });

      res.json({
        message:
          "Task deleted",
      });

    } catch (error) {

      res.status(500).json({
        error:
          error.message,
      });
    }
  }
);

app.patch("/api/tasks/:id",auth, async (req, res) => {

  try {

    const updatedTask =
      await Task.findOneAndUpdate(
        {
          _id: req.params.id,
          userId: req.user.userId,
        },
        {
          ...req.body,
        },
        {
          new: true,
        },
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

app.post(
  "/api/register",

  async (req, res) => {

    try {

      const {
        email,
        password,
      } = req.body;

      const existingUser =
          await User.findOne({
        email,
      });

      if (existingUser) {

        return res
            .status(400)
            .json({
          message:
              "User already exists",
        });
      }

      const hashedPassword =
          await bcrypt.hash(
        password,
        10,
      );

      const user =
          await User.create({

        email,

        password:
            hashedPassword,
      });

      res.status(201).json({

        message:
            "User created",

        userId:
            user._id,
      });

    } catch (error) {

      res.status(500).json({

        error:
            error.message,
      });
    }
  }
);


app.post("/api/login",async (req, res) => {
    try {
      const {
        email,
        password,
      } = req.body;

      const user =
          await User.findOne({
        email,
      });

      if (!user) {

        return res
            .status(400)
            .json({
          message:
              "Invalid credentials",
        });
      }

      const isMatch =
          await bcrypt.compare(
        password,
        user.password,
      );

      if (!isMatch) {

        return res
            .status(400)
            .json({
          message:
              "Invalid credentials",
        });
      }

      const token =
          jwt.sign(

        {
          userId:
              user._id,
          email:
              user.email,
        },

        process.env.JWT_SECRET,

        {
          expiresIn: "7d",
        }
      );

      res.json({

        token,

        userId:
            user._id,

        email:
            user.email,
      });

    } catch (error) {

      res.status(500).json({

        error:
            error.message,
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
