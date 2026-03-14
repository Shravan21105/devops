FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copy build metadata first to improve layer caching.
COPY pom.xml .
COPY .mvn .mvn
COPY mvnw mvnw
RUN chmod +x mvnw
RUN ./mvnw -B -DskipTests dependency:go-offline

COPY src src
RUN ./mvnw -B clean package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/*.jar /app/app.jar

EXPOSE 9096
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
