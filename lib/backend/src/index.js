require('dotenv').config();
const express = require('express');
const cors = require('cors');
const wordRoutes = require('./routes/words');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Routes
app.use('/words', wordRoutes);

// Health check
app.get('/', (req, res) => {
  res.json({ status: 'LingoBreeze API running 🚀' });
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
