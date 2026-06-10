// Task model definition
const mongoose = require("mongoose");

const taskSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
  },

  description: {
    type: String,
    default: "",
  },

  priority: {
    type: String,
    enum: [
      "Low",
      "Medium",
      "High",
    ],
    default: "Medium",
  },
  
  dueDate: {
  type: Date,
  },

  imagePath: {
  type: String,
  default: "",
  },
  userId: {
    type: String,
    required: true,
  },
  completed: {
    type: Boolean,
    default: false,
  },

});

module.exports =
  mongoose.model(
    "Task",
    taskSchema
  );