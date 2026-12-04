-- Rewrites stored file URLs from the old R2 domain to files.furqonaugust.id.
-- Run together with changing the backend's R2_PUBLIC_URL, because deleting a
-- file relies on its URL starting with that value. Safe to run more than once.
-- Back up the database first.

\set ON_ERROR_STOP on
\set old '''https://capstone-image.furqonaugust.site/'''
\set new '''https://files.furqonaugust.id/'''

BEGIN;

UPDATE "users" SET "avatarUrl" = replace("avatarUrl", :old, :new)
  WHERE starts_with("avatarUrl", :old);
UPDATE "animals" SET "thumbnailUrl" = replace("thumbnailUrl", :old, :new)
  WHERE starts_with("thumbnailUrl", :old);
UPDATE "animals" SET "hintImageUrl" = replace("hintImageUrl", :old, :new)
  WHERE starts_with("hintImageUrl", :old);
UPDATE "animals" SET "traceImageUrl" = replace("traceImageUrl", :old, :new)
  WHERE starts_with("traceImageUrl", :old);
UPDATE "ml_models" SET "fileUrl" = replace("fileUrl", :old, :new)
  WHERE starts_with("fileUrl", :old);
UPDATE "ml_models" SET "labelsUrl" = replace("labelsUrl", :old, :new)
  WHERE starts_with("labelsUrl", :old);
UPDATE "game_sessions" SET "imageUrl" = replace("imageUrl", :old, :new)
  WHERE starts_with("imageUrl", :old);
UPDATE "shop_items" SET "imageUrl" = replace("imageUrl", :old, :new)
  WHERE starts_with("imageUrl", :old);

COMMIT;
