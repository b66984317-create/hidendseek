BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "player" ADD COLUMN "headStartVoteSeconds" bigint;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "room" ADD COLUMN "headStartSeconds" bigint;

--
-- MIGRATION VERSION FOR hide_and_seek
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('hide_and_seek', '20261213150640353-head_start_round_flow', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261213150640353-head_start_round_flow', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
