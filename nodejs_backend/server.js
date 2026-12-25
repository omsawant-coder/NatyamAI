const express = require('express');
const admin = require('firebase-admin');
const cors = require('cors');
const bcrypt = require('bcryptjs');
require('dotenv').config();

const app = express();

app.use(cors());
app.use(express.json());

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL:"https://natyam-ai-default-rtdb.firebaseio.com"
});

const db = admin.firestore();
const realtimeDb = admin.database();

app.post('/api/auth/signup', async (req, res) => {
  try {
    const { email, name, mobile, password } = req.body;

    if (!email || !name || !mobile || !password) {
      return res.status(400).json({ 
        success: false, 
        message: 'Email, name, mobile, and password are required' 
      });
    }

    if (password.length < 6) {
      return res.status(400).json({ 
        success: false, 
        message: 'Password must be at least 6 characters' 
      });
    }

    const userQuery = await db.collection('users')
      .where('email', '==', email)
      .limit(1)
      .get();

    if (!userQuery.empty) {
      return res.status(400).json({ 
        success: false, 
        message: 'Email already registered' 
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const userData = {
      email,
      name,
      mobile,
      password: hashedPassword,
      createdAt: new Date().toISOString(),
    };

    const userRef = await db.collection('users').add(userData);

    const responseData = {
      _id: userRef.id,
      email: userData.email,
      name: userData.name,
      mobile: userData.mobile,
      createdAt: userData.createdAt,
    };

    res.status(201).json({
      success: true,
      message: 'User registered successfully',
      data: responseData
    });
  } catch (error) {
    console.error('Signup error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Server error during signup' 
    });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ 
        success: false, 
        message: 'Email and password are required' 
      });
    }

    const userQuery = await db.collection('users')
      .where('email', '==', email)
      .limit(1)
      .get();

    if (userQuery.empty) {
      return res.status(401).json({ 
        success: false, 
        message: 'Invalid email or password' 
      });
    }

    const userDoc = userQuery.docs[0];
    const userData = userDoc.data();

    const isPasswordValid = await bcrypt.compare(password, userData.password);

    if (!isPasswordValid) {
      return res.status(401).json({ 
        success: false, 
        message: 'Invalid email or password' 
      });
    }

    const responseData = {
      _id: userDoc.id,
      email: userData.email,
      name: userData.name,
      mobile: userData.mobile,
      createdAt: userData.createdAt,
    };

    res.json({
      success: true,
      message: 'Login successful',
      data: responseData
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Server error during login' 
    });
  }
});

app.post('/api/progress/update', async (req, res) => {
  try {
    const { userId, mudraName, isCompleted } = req.body;

    if (!userId || !mudraName) {
      return res.status(400).json({ 
        success: false, 
        message: 'User ID and mudra name are required' 
      });
    }

    const progressRef = db.collection('userProgress').doc(userId);
    const progressDoc = await progressRef.get();

    let progressData;
    if (!progressDoc.exists) {
      progressData = {
        userId,
        completedMudras: {},
        totalPoints: 0,
        lastUpdated: new Date().toISOString(),
      };
    } else {
      progressData = progressDoc.data();
    }

    if (isCompleted && !progressData.completedMudras[mudraName]) {
      progressData.completedMudras[mudraName] = {
        completed: true,
        completedAt: new Date().toISOString(),
      };
      progressData.totalPoints = (progressData.totalPoints || 0) + 10;
    }

    progressData.lastUpdated = new Date().toISOString();

    await progressRef.set(progressData);

    res.json({
      success: true,
      message: 'Progress updated successfully',
      data: {
        totalPoints: progressData.totalPoints,
        completedCount: Object.keys(progressData.completedMudras).length,
        completedMudras: progressData.completedMudras,
      }
    });
  } catch (error) {
    console.error('Update progress error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Server error during progress update' 
    });
  }
});

app.get('/api/progress/:userId', async (req, res) => {
  try {
    const { userId } = req.params;

    if (!userId) {
      return res.status(400).json({ 
        success: false, 
        message: 'User ID is required' 
      });
    }

    const progressDoc = await db.collection('userProgress').doc(userId).get();

    if (!progressDoc.exists) {
      return res.json({
        success: true,
        data: {
          userId,
          totalPoints: 0,
          completedCount: 0,
          completedMudras: {},
        }
      });
    }

    const progressData = progressDoc.data();

    res.json({
      success: true,
      data: {
        userId: progressData.userId,
        totalPoints: progressData.totalPoints || 0,
        completedCount: Object.keys(progressData.completedMudras || {}).length,
        completedMudras: progressData.completedMudras || {},
        lastUpdated: progressData.lastUpdated,
      }
    });
  } catch (error) {
    console.error('Get progress error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Server error during progress fetch' 
    });
  }
});

// Get live mudra detection data from Realtime Database
app.get('/api/live-mudra', async (req, res) => {
  try {
    const mudraDetectionRef = realtimeDb.ref('mudra_detection');
    const snapshot = await mudraDetectionRef.once('value');

    if (!snapshot.exists()) {
      return res.json({
        success: true,
        message: 'No mudra detection data available',
        data: null
      });
    }

    const mudraData = snapshot.val();

    res.json({
      success: true,
      message: 'Live mudra data retrieved successfully',
      data: {
        detectedMudraName: mudraData.detectedMudraName || null,
        confidence: mudraData.confidence || 0,
        lastUpdatedAt: mudraData.lastUpdatedAt || null
      }
    });
  } catch (error) {
    console.error('Live mudra fetch error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error during live mudra fetch',
      error: error.message
    });
  }
});

app.get('/api/health', (req, res) => {
  res.json({ success: true, message: 'Server is running' });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
  console.log(`Accessible at http://0.0.0.0:${PORT}`);
  console.log(`Firestore connected`);
});
