const express = require('express');
const router = express.Router();
const { db } = require('../firebase/admin');

const COLLECTION = 'vocabulary';

// GET /words - Retrieve all saved vocabulary words
router.get('/', async (req, res) => {
  try {
    const snapshot = await db
      .collection(COLLECTION)
      .orderBy('createdAt', 'desc')
      .get();

    if (snapshot.empty) {
      return res.status(200).json({ success: true, data: [] });
    }

    const words = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
      createdAt: doc.data().createdAt?.toDate?.()?.toISOString() || null,
    }));

    return res.status(200).json({ success: true, data: words });
  } catch (error) {
    console.error('Error fetching words:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch words',
      error: error.message,
    });
  }
});

module.exports = router;
