const gameSessionService = require('../../src/modules/game-sessions/gamesession.service');
const { uploadToR2, deleteFromR2 } = require('../../src/utils/cloudflare');

jest.mock('../../src/utils/cloudflare', () => ({
  uploadToR2: jest.fn(),
  deleteFromR2: jest.fn(),
}));

describe('Game Session Service', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    // Mock prisma.$transaction to execute the callback with the prismaMock object
    prismaMock.$transaction.mockImplementation((callback) => callback(prismaMock));
  });

  describe('createSession', () => {
    it('should create a game session, update user points, create stats if absent', async () => {
      const data = {
        animalId: 'a1',
        modelId: 'm1',
        predictionLabel: 'Cat',
        confidenceScore: 0.95,
        gameScore: 90,
        focusScore: 85,
        drawingDuration: 120,
        startedAt: '2023-10-10T10:00:00Z',
      };
      const userId = 'u1';
      const file = {
        originalname: 'test.png',
        buffer: Buffer.from('test'),
        mimetype: 'image/png'
      };

      uploadToR2.mockResolvedValue('https://example.com/test.png');
      prismaMock.gameSession.create.mockResolvedValue({ id: 'gs1', ...data, imageUrl: 'https://example.com/test.png' });
      prismaMock.user.update.mockResolvedValue({});
      prismaMock.userStatistic.findUnique.mockResolvedValue(null); // Stat not present
      prismaMock.userStatistic.create.mockResolvedValue({});

      const result = await gameSessionService.createSession(userId, data, file);

      expect(result).toHaveProperty('id', 'gs1');
      expect(uploadToR2).toHaveBeenCalledWith(file.buffer, expect.stringContaining(`sessions/${userId}/`), file.mimetype);
      expect(prismaMock.$transaction).toHaveBeenCalled();
      expect(prismaMock.gameSession.create).toHaveBeenCalledWith(expect.objectContaining({
        data: expect.objectContaining({ userId, animalId: data.animalId, gameScore: data.gameScore, imageUrl: 'https://example.com/test.png' })
      }));
      expect(prismaMock.user.update).toHaveBeenCalledWith({
        where: { id: userId },
        data: { totalPoint: { increment: 90 } },
      });
      expect(prismaMock.userStatistic.create).toHaveBeenCalled();

    });

    it('should update user stats if they already exist without file upload', async () => {
      const data = {
        animalId: 'a1',
        modelId: 'm1',
        predictionLabel: 'Cat',
        confidenceScore: 0.95,
        gameScore: 90,
        focusScore: 85,
        drawingDuration: 120,
        startedAt: '2023-10-10T10:00:00Z',
      };
      const userId = 'u1';

      prismaMock.gameSession.create.mockResolvedValue({ id: 'gs1', ...data, imageUrl: null });
      prismaMock.user.update.mockResolvedValue({});
      
      const existingStat = {
        userId,
        totalGames: 5,
        totalScore: 400,
        highestScore: 88,
        totalDrawingTime: 600,
        averageFocus: 80,
      };
      prismaMock.userStatistic.findUnique.mockResolvedValue(existingStat);
      prismaMock.userStatistic.update.mockResolvedValue({});

      await gameSessionService.createSession(userId, data, null);

      expect(uploadToR2).not.toHaveBeenCalled();
      expect(prismaMock.gameSession.create).toHaveBeenCalledWith(expect.objectContaining({
        data: expect.objectContaining({ imageUrl: null })
      }));
      expect(prismaMock.userStatistic.update).toHaveBeenCalledWith({
        where: { userId },
        data: {
          totalGames: 6,
          totalScore: 490,
          highestScore: 90, // max(88, 90)
          totalDrawingTime: 720,
          averageFocus: expect.any(Number),
        }
      });
    });
  });

  describe('createSession duplicates', () => {
    it('returns the stored session without counting a repeated submit again', async () => {
      const stored = { id: 'gs1' };
      uploadToR2.mockResolvedValue('https://example.com/again.png');
      prismaMock.gameSession.findFirst.mockResolvedValue(stored);

      const result = await gameSessionService.createSession(
        'u1',
        { animalId: 'a1', gameScore: 90, startedAt: '2023-10-10T10:00:00.500Z' },
        { originalname: 'again.png', buffer: Buffer.from('x'), mimetype: 'image/png' },
      );

      expect(result).toBe(stored);
      expect(prismaMock.$queryRaw).toHaveBeenCalled();
      expect(prismaMock.gameSession.findFirst).toHaveBeenCalledWith({
        where: {
          userId: 'u1',
          animalId: 'a1',
          startedAt: {
            gte: new Date('2023-10-10T09:59:58.500Z'),
            lte: new Date('2023-10-10T10:00:02.500Z'),
          },
        },
      });
      expect(prismaMock.gameSession.create).not.toHaveBeenCalled();
      expect(prismaMock.user.update).not.toHaveBeenCalled();
      expect(deleteFromR2).toHaveBeenCalledWith(expect.stringMatching(/^sessions\/u1\/.+\.png$/));
    });
  });

  describe('getMySessions', () => {
    it('should return paginated sessions and metadata', async () => {
      prismaMock.gameSession.count.mockResolvedValue(15);
      prismaMock.gameSession.findMany.mockResolvedValue([{ id: 'gs1' }, { id: 'gs2' }]);

      const result = await gameSessionService.getMySessions('u1', 2, 2);

      expect(prismaMock.gameSession.count).toHaveBeenCalledWith({ where: { userId: 'u1' } });
      expect(prismaMock.gameSession.findMany).toHaveBeenCalledWith(expect.objectContaining({
        where: { userId: 'u1' },
        skip: 2,
        take: 2,
      }));
      expect(result.data).toHaveLength(2);
      expect(result.meta).toEqual({
        total: 15,
        page: 2,
        limit: 2,
        totalPages: 8,
      });
    });
  });

  describe('getSessionById', () => {
    it('should throw an error if session is not found', async () => {
      prismaMock.gameSession.findUnique.mockResolvedValue(null);
      await expect(gameSessionService.getSessionById('gs1', 'u1')).rejects.toThrow('Game session not found');
    });

    it('should throw an error if session belongs to another user', async () => {
      prismaMock.gameSession.findUnique.mockResolvedValue({ id: 'gs1', userId: 'u2' });
      await expect(gameSessionService.getSessionById('gs1', 'u1')).rejects.toThrow('Forbidden: This session does not belong to you');
    });

    it('should return session if found and belongs to user', async () => {
      const session = { id: 'gs1', userId: 'u1' };
      prismaMock.gameSession.findUnique.mockResolvedValue(session);
      const result = await gameSessionService.getSessionById('gs1', 'u1');
      expect(result).toEqual(session);
    });
  });
});
