# multi-stage build: build with Maven, run with a lightweight JRE image
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /workspace

# copy only what is needed for dependency resolution first (speeds up rebuilds)
COPY pom.xml .
COPY src ./src

# build the application (skip tests to speed up; remove -DskipTests to run tests)
RUN mvn -B -DskipTests package

# runtime image
FROM eclipse-temurin:17-jre
WORKDIR /app

# copy jar produced by the build stage. Uses a wildcard so exact artifact name doesn't matter.
COPY --from=build /workspace/target/*.jar app.jar

# (optional) expose a port if your app listens on one (uncomment and change if needed)
# EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
