'use strict';
const { randomUUID } = require('crypto');
const prisma = require('../../config/database');
const { uploadToR2, deleteFromR2 } = require('../../utils/cloudflare');
const { lockUser } = require('../../utils/lockUser');

// A repeated submit of one drawing carries (almost) the same start time. Two
// real drawings cannot start this close together.
const DUPLICATE_WINDOW_MS = 2000;

const createSession = async (userId, data, file) => {
  let imageUrl = null;
  let imageKey = null;
  if (file) {
    const fileExtension = file.originalname.split('.').pop();
    // Unique per request: a discarded duplicate must not share the kept file.
    imageKey = `sessions/${userId}/${randomUUID()}.${fileExtension}`;
    imageUrl = await uploadToR2(file.buffer, imageKey, file.mimetype);
  }
  const startedAt = new Date(data.startedAt);

  // Use a Prisma transaction to ensure both operations succeed or fail together
  const { session: sessionResult, isDuplicate } = await prisma.$transaction(async (tx) => {
    await lockUser(tx, userId);

    const existing = await tx.gameSession.findFirst({
      where: {
        userId,
        animalId: data.animalId,
        startedAt: {
          gte: new Date(startedAt.getTime() - DUPLICATE_WINDOW_MS),
          lte: new Date(startedAt.getTime() + DUPLICATE_WINDOW_MS),
        },
      },
    });
    if (existing) {
      return { session: existing, isDuplicate: true };
    }

    // 1. Create the game session
    const session = await tx.gameSession.create({
      data: {
        userId,
        animalId: data.animalId,
        modelId: data.modelId,
        predictionLabel: data.predictionLabel,
        confidenceScore: data.confidenceScore,
        gameScore: data.gameScore,
        focusScore: data.focusScore,
        drawingDuration: data.drawingDuration,
        imageUrl,
        startedAt,
      },
    });

    // 2. Add the gameScore to the user's totalPoint
    await tx.user.update({
      where: { id: userId },
      data: {
        totalPoint: {
          increment: data.gameScore,
        },
      },
    });

    // 3. Update UserStatistic
    const userStat = await tx.userStatistic.findUnique({ where: { userId } });
    if (userStat) {
      const newTotalGames = userStat.totalGames + 1;
      const newTotalScore = userStat.totalScore + data.gameScore;
      const newHighestScore = Math.max(userStat.highestScore, data.gameScore);
      const newTotalDrawingTime = userStat.totalDrawingTime + data.drawingDuration;
      const focus = data.focusScore || 0;
      const newAverageFocus = ((userStat.averageFocus * userStat.totalGames) + focus) / newTotalGames;

      await tx.userStatistic.update({
        where: { userId },
        data: {
          totalGames: newTotalGames,
          totalScore: newTotalScore,
          highestScore: newHighestScore,
          totalDrawingTime: newTotalDrawingTime,
          averageFocus: newAverageFocus,
        }
      });
    } else {
      await tx.userStatistic.create({
        data: {
          userId,
          totalGames: 1,
          totalScore: data.gameScore,
          highestScore: data.gameScore,
          totalDrawingTime: data.drawingDuration,
          averageFocus: data.focusScore || 0,
        }
      });
    }


    return { session, isDuplicate: false };
  });

  // Already counted: answer with the stored session and drop the extra image.
  if (isDuplicate) {
    if (imageKey) await deleteFromR2(imageKey);
    return sessionResult;
  }

  // Call adaptive learning logic after successful transaction
  try {
    const analyticsService = require('../analytics/analytics.service');
    await analyticsService.updateLearningProfile(userId, {
      animalId: data.animalId,
      gameScore: data.gameScore,
      confidenceScore: data.confidenceScore,
    });
  } catch (err) {
    // We don't want to fail the session creation if analytics fails
    const logger = require('../../utils/logger');
    logger.error('Failed to update learning profile:', err);
  }

  return sessionResult;
};

const getMySessions = async (userId, page = 1, limit = 10) => {
  const skip = (page - 1) * limit;
  const [total, data] = await Promise.all([
    prisma.gameSession.count({ where: { userId } }),
    prisma.gameSession.findMany({
      where: { userId },
      include: {
        animal: {
          select: { id: true, name: true, thumbnailUrl: true },
        },
        model: {
          select: { id: true, name: true, version: true },
        },
      },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    })
  ]);
  return { data, meta: { total, page, limit, totalPages: Math.ceil(total / limit) } };
};

const getAllSessions = async (page = 1, limit = 10, userId = undefined) => {
  const skip = (page - 1) * limit;
  const where = userId ? { userId } : {};
  
  const [total, data] = await Promise.all([
    prisma.gameSession.count({ where }),
    prisma.gameSession.findMany({
      where,
      include: {
        user: { select: { id: true, username: true, displayName: true, email: true } },
        animal: { select: { id: true, name: true, thumbnailUrl: true } },
        model: { select: { id: true, name: true, version: true } },
      },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    })
  ]);
  return { data, meta: { total, page, limit, totalPages: Math.ceil(total / limit) } };
};

const getSessionById = async (id, user) => {
  const session = await prisma.gameSession.findUnique({
    where: { id },
    include: {
      animal: true,
      model: true,
      user: { select: { id: true, username: true, displayName: true, email: true, avatarUrl: true } },
    },
  });

  if (!session) {
    const error = new Error('Game session not found');
    error.statusCode = 404;
    throw error;
  }

  if (session.userId !== user.userId && user.role !== 'ADMIN') {
    const error = new Error('Forbidden: This session does not belong to you');
    error.statusCode = 403;
    throw error;
  }

  return session;
};

const getSessionsForExport = async (userId = undefined) => {
  const where = userId ? { userId } : {};
  
  return prisma.gameSession.findMany({
    where,
    include: {
      user: { select: { username: true, email: true } },
      animal: { select: { name: true } },
      model: { select: { name: true, version: true } },
    },
    orderBy: { createdAt: 'desc' },
  });
};

module.exports = {
  createSession,
  getMySessions,
  getAllSessions,
  getSessionById,
  getSessionsForExport,
};
