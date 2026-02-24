FROM gradle:8-jdk21 AS build

WORKDIR /app

COPY ./kafka-producer-demo/build.gradle ./
COPY ./kafka-producer-demo/gradlew ./
COPY ./kafka-producer-demo/gradle ./gradle/
COPY ./kafka-producer-demo/lombok.config ./

RUN --mount=type=cache,id=gradle-cache-kafka-producer-demo,target=/home/gradle/.gradle \
    chmod +x ./gradlew && \
    ./gradlew dependencies --no-daemon -Dorg.gradle.vfs.watch=false

COPY ./kafka-producer-demo/src ./src/

RUN --mount=type=cache,id=gradle-cache-kafka-producer-demo,target=/home/gradle/.gradle \
    ./gradlew build -x test --no-daemon -Dorg.gradle.vfs.watch=false

FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

COPY --from=build /app/build/libs/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]