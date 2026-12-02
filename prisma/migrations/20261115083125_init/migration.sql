-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "discordUserId" TEXT NOT NULL,
    "displayName" TEXT,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL
);

-- CreateTable
CREATE TABLE "Station" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "evaNumber" TEXT NOT NULL,
    "ifopt" TEXT,
    "stada" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL
);

-- CreateTable
CREATE TABLE "LocalizedStationName" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "stationId" TEXT NOT NULL,
    "language" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    CONSTRAINT "LocalizedStationName_stationId_fkey" FOREIGN KEY ("stationId") REFERENCES "Station" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "Line" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "name" TEXT NOT NULL,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- CreateTable
CREATE TABLE "MonitoredRoute" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "name" TEXT NOT NULL,
    "lineId" TEXT NOT NULL,
    "originStationId" TEXT NOT NULL,
    "destinationStationId" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "MonitoredRoute_lineId_fkey" FOREIGN KEY ("lineId") REFERENCES "Line" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "MonitoredRoute_originStationId_fkey" FOREIGN KEY ("originStationId") REFERENCES "Station" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "MonitoredRoute_destinationStationId_fkey" FOREIGN KEY ("destinationStationId") REFERENCES "Station" ("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "UserRouteSubscription" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "userId" TEXT NOT NULL,
    "routeId" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    "delayThresholdMinutes" INTEGER NOT NULL DEFAULT 10,
    "notifyCancellations" BOOLEAN NOT NULL DEFAULT true,
    "notifyReplacementBus" BOOLEAN NOT NULL DEFAULT true,
    "notifyPlatformChanges" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "UserRouteSubscription_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "UserRouteSubscription_routeId_fkey" FOREIGN KEY ("routeId") REFERENCES "MonitoredRoute" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "UserNotificationSchedule" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "subscriptionId" TEXT NOT NULL,
    "weekday" INTEGER NOT NULL,
    "startTime" TEXT NOT NULL,
    "endTime" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    CONSTRAINT "UserNotificationSchedule_subscriptionId_fkey" FOREIGN KEY ("subscriptionId") REFERENCES "UserRouteSubscription" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "DepartureObservation" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "routeId" TEXT NOT NULL,
    "journeyId" TEXT NOT NULL,
    "departureId" TEXT,
    "serviceDate" TEXT NOT NULL,
    "scheduledDeparture" DATETIME NOT NULL,
    "estimatedDeparture" DATETIME,
    "delayMinutes" INTEGER,
    "status" TEXT NOT NULL DEFAULT 'SCHEDULED',
    "platform" TEXT,
    "estimatedPlatform" TEXT,
    "lastSeenAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "DepartureObservation_routeId_fkey" FOREIGN KEY ("routeId") REFERENCES "MonitoredRoute" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "TrainAlert" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "observationId" TEXT NOT NULL,
    "alertType" TEXT NOT NULL,
    "dedupeKey" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "sentAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "TrainAlert_observationId_fkey" FOREIGN KEY ("observationId") REFERENCES "DepartureObservation" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateIndex
CREATE UNIQUE INDEX "User_discordUserId_key" ON "User"("discordUserId");

-- CreateIndex
CREATE UNIQUE INDEX "Station_evaNumber_key" ON "Station"("evaNumber");

-- CreateIndex
CREATE UNIQUE INDEX "LocalizedStationName_stationId_language_key" ON "LocalizedStationName"("stationId", "language");

-- CreateIndex
CREATE UNIQUE INDEX "Line_name_key" ON "Line"("name");

-- CreateIndex
CREATE INDEX "MonitoredRoute_enabled_idx" ON "MonitoredRoute"("enabled");

-- CreateIndex
CREATE UNIQUE INDEX "MonitoredRoute_lineId_originStationId_destinationStationId_key" ON "MonitoredRoute"("lineId", "originStationId", "destinationStationId");

-- CreateIndex
CREATE INDEX "UserRouteSubscription_routeId_enabled_idx" ON "UserRouteSubscription"("routeId", "enabled");

-- CreateIndex
CREATE UNIQUE INDEX "UserRouteSubscription_userId_routeId_key" ON "UserRouteSubscription"("userId", "routeId");

-- CreateIndex
CREATE INDEX "UserNotificationSchedule_subscriptionId_weekday_enabled_idx" ON "UserNotificationSchedule"("subscriptionId", "weekday", "enabled");

-- CreateIndex
CREATE INDEX "DepartureObservation_routeId_serviceDate_idx" ON "DepartureObservation"("routeId", "serviceDate");

-- CreateIndex
CREATE INDEX "DepartureObservation_status_idx" ON "DepartureObservation"("status");

-- CreateIndex
CREATE UNIQUE INDEX "DepartureObservation_journeyId_serviceDate_key" ON "DepartureObservation"("journeyId", "serviceDate");

-- CreateIndex
CREATE UNIQUE INDEX "TrainAlert_dedupeKey_key" ON "TrainAlert"("dedupeKey");

-- CreateIndex
CREATE INDEX "TrainAlert_observationId_alertType_idx" ON "TrainAlert"("observationId", "alertType");
