'use strict';

/**
 * Lock the user's row until the surrounding transaction ends, so requests that
 * read and then change that user's data run one at a time.
 * @param {object} tx - Prisma transaction client
 * @param {string} userId
 */
const lockUser = (tx, userId) =>
  tx.$queryRaw`SELECT "id" FROM "users" WHERE "id" = ${userId} FOR UPDATE`;

module.exports = { lockUser };
