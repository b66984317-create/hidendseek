BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_user" (
    "id" bigserial PRIMARY KEY,
    "username" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "app_user_username_idx" ON "app_user" USING btree ("username");

-- Preserve existing players and assign each a unique account name.
ALTER TABLE "player" ADD COLUMN "userId" bigint;
INSERT INTO "app_user" ("username")
SELECT CASE
    WHEN trim(p."name") = '' THEN 'player_' || p."id"::text
    WHEN count(*) OVER (PARTITION BY lower(trim(p."name"))) = 1
        THEN lower(trim(p."name"))
    ELSE lower(trim(p."name")) || '_' || p."id"::text
END
FROM "player" p;
UPDATE "player" p
SET "userId" = u."id"
FROM "app_user" u
WHERE u."username" = CASE
    WHEN trim(p."name") = '' THEN 'player_' || p."id"::text
    WHEN (SELECT count(*) FROM "player" p2
          WHERE lower(trim(p2."name")) = lower(trim(p."name"))) = 1
        THEN lower(trim(p."name"))
    ELSE lower(trim(p."name")) || '_' || p."id"::text
END;
ALTER TABLE "player" ALTER COLUMN "userId" SET NOT NULL;
ALTER TABLE "player" DROP COLUMN "name";

-- Indexes
CREATE UNIQUE INDEX "player_user_room_idx" ON "player" USING btree ("userId", "roomId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "player" DROP CONSTRAINT "player_fk_0";
ALTER TABLE ONLY "player"
    ADD CONSTRAINT "player_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "app_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "player"
    ADD CONSTRAINT "player_fk_1"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR hide_and_seek
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('hide_and_seek', '20261212181756687-username_lobby', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261212181756687-username_lobby', "timestamp" = now();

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
