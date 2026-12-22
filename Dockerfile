# ============================================================
# STAGE 1 - BUILD
# ============================================================

FROM maven:3.9-eclipse-temurin-21 AS builder

WORKDIR /build

COPY pom.xml .

RUN mvn dependency:go-offline

COPY src ./src

RUN mvn clean package -DskipTests


# ============================================================
# STAGE 2 - RUNTIME
# ============================================================

FROM eclipse-temurin:21-jre
ARG OCI_REVISION
ARG OCI_CREATED
ARG OCI_VERSION

LABEL org.opencontainers.image.source="https://github.com/SirAlex87/AdventOfCode" \
      org.opencontainers.image.revision="${OCI_REVISION}" \
      org.opencontainers.image.created="${OCI_CREATED}" \
      org.opencontainers.image.title="AdventOfCode" \
      org.opencontainers.image.version="${OCI_VERSION}" \
      org.opencontainers.image.description="Spring Boot AdventOfCode application"

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder \
    /build/target/AdventOfCode-0.0.1-SNAPSHOT.jar \
    application.jar

EXPOSE 8080

HEALTHCHECK \
    --interval=10s \
    --timeout=3s \
    --start-period=20s \
    --retries=3 \
    CMD curl -fsS http://127.0.0.1:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "application.jar"]
